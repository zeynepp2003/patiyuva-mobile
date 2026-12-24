# 05 – Kimlik Doğrulama ve Profil Yönetimi

## Amaç

PatiYuva uygulamasında kullanıcıların kayıt olmasını,
giriş yapmasını, oturumlarını yönetmesini ve profil
bilgilerini güncellemesini sağlamak.

Kimlik doğrulama işlemlerini Supabase Auth üzerinden
gerçekleştirmek ve kullanıcıları rollerine uygun
ekranlara yönlendirmek.

## Bağlam

- prompts/README.md
- prompts/01-mimari-ve-kurulum.md
- prompts/02-veri-modelleri.md
- prompts/03-supabase-ve-veritabani.md
- prompts/04-tema-ve-tasarim.md

Önceki aşamalarda oluşturulan veri modelleri,
Supabase yapılandırması, tema ve ortak arayüz
bileşenleri kullanılacaktır.

## İlgili Gereksinimler

- FR-01
- FR-02
- FR-03
- FR-04
- FR-05
- FR-06

## İlgili Ekranlar

- S-01 Giriş
- S-02 Kayıt
- S-22 Profil ve Ayarlar

## Kullanılacak Veri Yapıları

- auth.users
- profiles
- roles
- shelter_members

## Genel Kurallar

- Supabase Auth kullan.
- Durum yönetiminde ChangeNotifier kullan.
- Veri erişiminde Repository Pattern uygula.
- Ekranlarda doğrudan Supabase sorgusu çalıştırma.
- Mevcut AppColors ve AppTheme sınıflarını kullan.
- Önceden oluşturulan ortak widgetları kullan.
- Bütün kullanıcı mesajlarını Türkçe göster.
- Şifreleri veritabanı tablolarında veya
  cihazda düz metin olarak saklama.
- Kullanıcıların kayıt sırasında rol seçmesine
  izin verme.
- Mevcut RLS politikalarını ve iş kurallarını koru.
- Mevcut çalışan özellikleri bozma.
- Dosyaların başına ilgili prompt numarasını ekle.

## Promptlar

### P-5.1 – Form doğrulama işlemleri

```text
lib/utils/validators.dart dosyasında Validators
isimli bir sınıf oluştur.

Private constructor ve static metotlar kullan.

Aşağıdaki doğrulama metotlarını oluştur.

- validateFullName
- validateEmail
- validatePhone
- validateCity
- validatePassword
- validateConfirmPassword

Doğrulama kuralları:

- Zorunlu alanlar boş bırakılamasın.
- Yalnızca boşluk içeren değerleri kabul etme.
- Ad soyad alanını kontrol et.
- E-posta adresinin formatını kontrol et.
- Telefon numarasının geçerli formatta
  olmasını kontrol et.
- Şehir alanının boş olmadığını kontrol et.
- Şifre en az 8 karakter olsun.
- Şifre ve şifre tekrarı aynı olsun.
- Şifrelerin içeriğini otomatik olarak değiştirme.
- Geçerli verilerde null döndür.
- Geçersiz verilerde Türkçe hata mesajı döndür.

Hata mesajları:

- Ad soyad alanı boş bırakılamaz.
- E-posta alanı boş bırakılamaz.
- Geçerli bir e-posta adresi giriniz.
- Telefon numarası boş bırakılamaz.
- Geçerli bir telefon numarası giriniz.
- Şehir alanı boş bırakılamaz.
- Şifre alanı boş bırakılamaz.
- Şifre en az 8 karakter olmalıdır.
- Şifreler eşleşmiyor.

Doğrulama işlemlerini arayüz kodlarından ayrı tut.
Harici doğrulama paketi kullanma.

Dosyanın başına P-5.1 yorumunu ekle.
```

### P-5.2 – Kimlik doğrulama repository sınıfı

```text
lib/repositories/auth_repository.dart dosyasında
AuthRepository isimli bir sınıf oluştur.

SupabaseClient nesnesini constructor üzerinden al.

Aşağıdaki işlemleri destekle.

- signUp
- signIn
- signOut
- currentUser
- currentSession
- authStateChanges

Kayıt işleminde aşağıdaki bilgileri al.

- fullName
- email
- phone
- city
- password

Supabase Auth signUp işlemini kullan.

Kullanıcı metadata alanlarına aşağıdaki bilgileri ekle.

- full_name
- phone
- city

Kullanıcı rolünü metadata üzerinden gönderme.

P-3.3 kapsamında oluşturulan handle_new_user
fonksiyonu ve on_auth_user_created trigger yapısı
profil kaydını otomatik oluşturacaktır.

Flutter tarafından profiles tablosuna ikinci bir
profil kaydı ekleme.

Giriş işleminde Supabase Auth signInWithPassword
metodunu kullan.

Çıkış işleminde Supabase Auth signOut metodunu kullan.

E-posta doğrulaması gereken durumlarda oturum
oluşmadan kayıt işleminin başarılı olabileceğini
dikkate al.

Kimlik doğrulama hatalarını yönet.

Şifreleri, erişim anahtarlarını ve oturum bilgilerini
log çıktısına yazdırma.

Repository içerisinde arayüz kodu kullanma.

Dosyanın başına P-5.2 yorumunu ekle.
```

### P-5.3 – Profil repository sınıfı

```text
lib/repositories/profile_repository.dart dosyasında
ProfileRepository isimli bir sınıf oluştur.

SupabaseClient nesnesini constructor üzerinden al.

Mevcut UserProfile ve Role modellerini kullan.

Aşağıdaki işlemleri destekle.

- getCurrentProfile
- getCurrentRole
- updateProfile
- getAvatarUrl
- validateAvatar

Profil fotoğrafı yükleme işlemini _uploadAvatar
isimli özel bir metot içerisinde gerçekleştir.

Eski profil fotoğrafını silmek için _removeAvatar
isimli özel bir metot oluştur.

updateProfile metodu isteğe bağlı olarak Uint8List
tipinde avatarBytes parametresi alabilsin.

Profil bilgilerini ve varsa yeni profil fotoğrafının
dosya yolunu tek bir veritabanı güncelleme işlemiyle
kaydet.

Fotoğraf seçilmediğinde mevcut profil fotoğrafını koru.

Dosya türü ve boyut doğrulamalarını validateAvatar
metodu içerisinde gerçekleştir.

Giriş yapan kullanıcının kimliğini Supabase Auth
üzerinden al.

Kullanıcının profil bilgilerini profiles tablosundan
getir.

Kullanıcının rolünü profiles.role_id ve roles.id
ilişkisi üzerinden belirle.

getCurrentRole metodu int tipinde roleId
parametresi alsın.

Daha önce alınan profil bilgisindeki roleId
değerini kullanarak roles tablosundan ilgili
rolü getir.

Rol bilgisi alınırken profiles tablosuna
tekrar sorgu gönderme.

Aşağıdaki profil alanlarının güncellenmesine izin ver.

- full_name
- phone
- city
- avatar_url

Kullanıcının id, role_id ve created_at alanlarını
değiştirmesine izin verme.

Kullanıcı başka bir kullanıcının profilini
güncelleyemesin.

Profil fotoğrafı yükleme işlemlerinde Supabase
Storage kullan.

Dosya yükleme ve güncelleme hatalarını yönet.

Dosyanın başına P-5.3 yorumunu ekle.
```

### P-5.4 – Oturum ve kullanıcı durumunun yönetilmesi

```text
lib/providers/auth_provider.dart dosyasında
AuthProvider isimli bir sınıf oluştur.

ChangeNotifier sınıfından türet.

AuthRepository ve ProfileRepository nesnelerini
constructor üzerinden al.

Aşağıdaki durumları yönet.

- isLoading
- isAuthenticated
- errorMessage
- currentProfile
- currentRole

Aşağıdaki işlemleri destekle.

- initialize
- signUp
- signIn
- signOut
- updateProfile
- clearError

Uygulama açıldığında mevcut oturumu kontrol et.

Geçerli oturum varsa kullanıcının profil ve rol
bilgilerini getir.

Oturum yoksa giriş ekranının gösterilmesini sağla.

Supabase Auth oturum değişikliklerini dinle.

Oturum sona erdiğinde kullanıcıya ait profil ve
rol bilgilerini temizle.

Profil yüklenemezse açıklayıcı hata mesajı göster
ve tekrar deneme imkânı sağla.

Asenkron işlemler sırasında yüklenme durumunu yönet.

Aynı işlemin eş zamanlı olarak birden fazla kez
başlatılmasını engelle.

Durum değişikliklerinde notifyListeners kullan.

Oturum dinleyicisini dispose içerisinde kapat.

BuildContext kullanarak ekran yönlendirmesi yapma.

Dosyanın başına P-5.4 yorumunu ekle.
```

### P-5.5 – Giriş ekranı

```text
lib/screens/auth/login_screen.dart dosyasında
LoginScreen isimli StatefulWidget oluştur.

PatiYuva uygulamasının mevcut renk paletini ve
ortak arayüz bileşenlerini kullan.

Ekran tasarımı:

- Kırık beyaz arka plan
- SafeArea kullanımı
- Dikey kaydırılabilir içerik
- Sağ ve sol tarafta 24 birim boşluk
- Üst bölümde ortalanmış uygulama logosu
- 100 x 100 boyutunda açık pudra pembesi daire
- Daire içerisinde 56 boyutunda adaçayı yeşili
  Icons.pets ikonu
- Logo altında PatiYuva uygulama adı
- Uygulama adı 28 boyutunda ve kalın yazı
- Başlık altında Hoş geldin! metni
- Yardımcı metinlerde AppColors.textSecondary

Form alanları:

- E-posta
- Şifre

E-posta alanında Icons.email_outlined kullan.
Şifre alanında Icons.lock_outline kullan.

Form alanlarında mevcut AppTextField bileşenini kullan.

Form alanları arasında 16 birim boşluk bırak.

Şifre alanında gösterme ve gizleme özelliği olsun.

Formun altına 24 birim boşluk bırak.

PrimaryButton kullanarak Giriş Yap butonu oluştur.

Butonun altında aşağıdaki metni göster.

Hesabın yok mu? Kayıt Ol

Kayıt Ol kısmı tıklanabilir olsun.

Kullanıcı kayıt ekranına geçebilsin.

Form doğrulamalarında Validators sınıfını kullan.

Geçerli bilgilerle AuthProvider üzerinden giriş yap.

İşlem devam ederken yüklenme göstergesi göster.

Hatalı giriş durumunda anlaşılır Türkçe mesaj göster.

Klavye açıldığında ekran taşması oluşmasın.

TextEditingController nesnelerini dispose et.

Dosyanın başına P-5.5 yorumunu ekle.
```

### P-5.6 – Kayıt ekranı

```text
lib/screens/auth/register_screen.dart dosyasında
RegisterScreen isimli StatefulWidget oluştur.

Giriş ekranıyla tutarlı bir tasarım uygula.

Ekran özellikleri:

- Kırık beyaz arka plan
- SafeArea kullanımı
- SingleChildScrollView kullanımı
- Sağ ve sol tarafta 24 birim boşluk
- Pati temalı uygulama logosu
- Hesap Oluştur başlığı
- Form alanları arasında 16 birim boşluk

Form alanlarını aşağıdaki sırayla oluştur.

1. Ad Soyad
2. E-posta
3. Telefon Numarası
4. Şehir
5. Şifre
6. Şifre Tekrarı

Alanlarda aşağıdaki ikonları kullan.

- Icons.person_outline
- Icons.email_outlined
- Icons.phone_outlined
- Icons.location_city_outlined
- Icons.lock_outline
- Icons.lock_outline

Mevcut AppTextField bileşenini kullan.

Telefon alanında telefon klavyesi kullan.

E-posta alanında e-posta klavyesi kullan.

Şifre alanlarında görünürlük kontrolü olsun.

Kullanıcı rolü seçimi ekleme.

Bütün alanları Validators sınıfıyla doğrula.

PrimaryButton kullanarak Kayıt Ol butonu oluştur.

Butonun altında aşağıdaki metni göster.

Zaten hesabın var mı? Giriş Yap

Giriş Yap kısmı tıklanabilir olsun.

Başarılı kayıt işleminde e-posta doğrulaması
gerekiyorsa kullanıcıyı bilgilendir.

Oturum oluşmuşsa rol bazlı yönlendirme yapısının
devreye girmesini sağla.

Kayıt işlemi sırasında butonu devre dışı bırak.

Controller nesnelerini dispose et.

Dosyanın başına P-5.6 yorumunu ekle.
```

### P-5.7 – Oturum kontrolü ve rol bazlı yönlendirme

```text
lib/screens/auth/auth_gate.dart dosyasında
AuthGate isimli bir bileşen oluştur.

Uygulama açıldığında AuthProvider üzerinden
oturum durumunu kontrol et.

Oturum kontrolü devam ederken mevcut StartScreen
ekranını göster.

Oturum bulunmuyorsa LoginScreen ekranını göster.

Geçerli oturum bulunduğunda aşağıdaki rol
eşleştirmelerine göre yönlendirme yap.

- user → UserHomeScreen
- volunteer → VolunteerHomeScreen
- veterinarian → VeterinarianHomeScreen
- shelter_manager → ShelterManagerHomeScreen

Henüz geliştirilmeyen ana ekranlar için geçici
ve sade ekranlar oluştur.

Geçici ekranlarda rol bilgisi, profil ekranına
erişim ve çıkış yapma seçeneği bulunsun.

İlgili modüllere ait iş kurallarını bu aşamada
geliştirme.

Bilinmeyen rol durumunda korumalı ekranlara
erişim verme.

Profil veya rol bilgisi alınamadığında mevcut
ErrorView bileşenini kullan.

Oturum kapatıldığında giriş ekranına dön.

Geri tuşuyla korumalı ekranlara erişilmesini engelle.

lib/main.dart dosyasında Supabase başlangıç
işlemlerini ve AppTheme.lightTheme yapısını koru.

Uygulamanın başlangıç yönlendirmesini AuthGate
üzerinden gerçekleştir.
Geçici ana ekranların üst bölümünde kullanıcının
profil fotoğrafını 100 x 100 boyutunda dairesel
olarak göster.

Profil fotoğrafı bulunmadığında açık pudra pembesi
daire içerisinde uygulamanın pati ikonunu göster.

Profil fotoğrafını AuthProvider üzerinden getir.

Fotoğraf yüklenirken yüklenme göstergesi göster.

Fotoğraf yüklenemezse varsayılan pati ikonunu göster.

Profil fotoğrafına dokunulduğunda profil ekranını aç.

Profil fotoğrafı değiştirildiğinde ana ekranda
güncel fotoğrafın görüntülenmesini sağla.

Aynı fotoğraf için gereksiz ağ istekleri oluşturma.

Bu davranışı bütün kullanıcı rolleri için ortak uygula.
Dosyaların başına P-5.7 yorumunu ekle.
```

### P-5.8 – Profil ve ayarlar ekranı

```text
lib/screens/profile/profile_screen.dart dosyasında
ProfileScreen isimli StatefulWidget oluştur.

Mevcut uygulama temasını kullan.

Üst bölümde Profilim başlığını göster.

Profil bilgileri:

- Profil fotoğrafı
- Ad soyad
- E-posta
- Telefon numarası
- Şehir
- Kullanıcı rolü

Profil fotoğrafını dairesel olarak göster.

Fotoğraf bulunmadığında pati ikonu kullan.

E-posta ve kullanıcı rolü salt okunur olsun.

Aşağıdaki alanlar düzenlenebilsin.

- Ad soyad
- Telefon numarası
- Şehir
- Profil fotoğrafı

Form alanlarında AppTextField kullan.

Değişiklikleri Kaydet butonunda PrimaryButton kullan.

Çıkış Yap butonunda SecondaryButton kullan.

Profil güncelleme işlemini AuthProvider üzerinden
gerçekleştir.

Başarılı güncelleme sonrasında kullanıcıyı bilgilendir.

Profil bilgilerinde değişiklik yapılmadığı sürece
Değişiklikleri Kaydet butonu pasif olsun.

Düzenlenebilir alanlardan en az biri değiştirildiğinde
buton aktif hale gelsin.

Alanlar eski değerlerine döndürüldüğünde veya
güncelleme başarıyla tamamlandığında buton
tekrar pasif hale gelsin.

Değişiklik yapılmadığında veritabanına gereksiz
güncelleme isteği gönderme.

Yüklenme ve hata durumlarını yönet.
Profil fotoğrafı seçildiğinde ekranda önizlemesini göster.

Fotoğraf seçimi de profil değişikliği olarak kabul edilsin.

Ad soyad, telefon numarası, şehir veya profil
fotoğrafında değişiklik yapılmadığı sürece
Değişiklikleri Kaydet butonu pasif olsun.

Kaydedilmemiş değişiklikler varken kullanıcı
ekrandan ayrılmak istediğinde onay penceresi göster.

Pencere başlığı Kaydedilmemiş Değişiklikler olsun.

Değişiklikleriniz kaydedilmedi. Çıkmak istediğinize
emin misiniz? mesajını göster.

Düzenlemeye Devam Et ve Değişiklikleri Sil
seçeneklerini sun.

Değişiklikler silinirse mevcut kayıtlı profil
bilgilerini ve profil fotoğrafını koru.
Dosyanın başına P-5.8 yorumunu ekle.
```

### P-5.9 – Profil fotoğrafı ve dosya yönetimi

```text
Profil fotoğraflarının Supabase Storage üzerinde
saklanmasını sağla.

avatars isimli private bucket kullan.

Dosya yolunu kullanıcı kimliğine göre oluştur.

Her kullanıcı yalnızca kendi klasöründeki profil
fotoğraflarını yükleyebilsin, görüntüleyebilsin,
güncelleyebilsin ve silebilsin.

Storage erişim kurallarını aşağıdaki dosyada oluştur.

supabase/sql/04_storage_policies.sql

Storage politikalarında auth.uid() kullan.

Kullanıcı kimliğini dosya yolunun ilk klasör
adıyla karşılaştır.

Yalnızca JPEG ve PNG formatlarını kabul et.

Maksimum dosya boyutunu 5 MB olarak belirle.

Dosya türü ve boyut kontrollerini hem uygulama
hem Storage yapılandırması üzerinden uygula.

Galeriden fotoğraf seçmek için image_picker
paketini kullan.

Gerekli platform izinlerini açıkla.

profiles.avatar_url alanında dosyanın Storage
yolunu sakla.

Özel fotoğrafları görüntülemek için süreli
erişim bağlantısı oluştur.

Geçici erişim bağlantısını veritabanına kaydetme.

Dosya yükleme işlemini repository katmanında
gerçekleştir.
Galeriden seçilen fotoğrafı kullanıcı kaydetme
işlemini onaylayana kadar geçici olarak bellekte tut.

Fotoğraf seçildiği anda Supabase Storage üzerine
yükleme yapma.

Fotoğraf yükleme işlemini yalnızca Değişiklikleri
Kaydet butonuna basıldığında gerçekleştir.

Yeni fotoğraf başarıyla yüklenip profil bilgileri
güncellendikten sonra eski fotoğrafı sil.

İşlem başarısız olduğunda mevcut profil fotoğrafını
koru ve kullanıcıya açıklayıcı bir hata mesajı göster.

Kaydedilmemiş fotoğrafları uygulamadan veya profil
ekranından çıkıldığında temizle.
Gerçek Supabase projesine otomatik olarak bağlanma.
SQL komutlarını yalnızca dosyada oluştur.
```

### P-5.10 – Kimlik doğrulama ve profil testleri

```text
Kimlik doğrulama ve profil işlemleri için birim
ve widget testleri oluştur.

Test dosyaları:

- test/validators_test.dart
- test/auth_provider_test.dart
- test/auth_screens_test.dart

Aşağıdaki senaryoları kontrol et.

1. Geçerli e-posta kabul edilmelidir.
2. Geçersiz e-posta reddedilmelidir.
3. Boş e-posta reddedilmelidir.
4. Yedi karakterli şifre reddedilmelidir.
5. Sekiz karakterli geçerli şifre kabul edilmelidir.
6. Eşleşmeyen şifreler reddedilmelidir.
7. Boş ad soyad reddedilmelidir.
8. Boş şehir reddedilmelidir.
9. Geçersiz telefon numarası reddedilmelidir.
10. Giriş ekranında gerekli alanlar görünmelidir.
11. Kayıt ekranında altı form alanı bulunmalıdır.
12. Giriş ekranından kayıt ekranına geçilebilmelidir.
13. Hatalı girişte hata mesajı gösterilmelidir.
14. Başarılı girişte profil bilgileri alınmalıdır.
15. Oturumu olmayan kullanıcı giriş ekranına
    yönlendirilmelidir.
16. Geçerli oturumda rol bazlı yönlendirme
    gerçekleştirilmelidir.
17. Çıkış sonrasında giriş ekranı açılmalıdır.
18. Profil bilgileri güncellenebilmelidir.
19. Kullanıcı kendi rolünü değiştirememelidir.
20. E-posta doğrulaması gereken kayıt işleminde
    kullanıcı bilgilendirilmelidir.
21. Profil bilgilerinde değişiklik yapılmadığında
    kaydet butonu pasif olmalıdır.
22. Profil bilgileri değiştirildiğinde kaydet
    butonu aktif olmalıdır.
23. Kaydedilmemiş değişikliklerle profil ekranından
    ayrılırken kullanıcıdan onay alınmalıdır.
24. Değişiklikler silindiğinde kayıtlı profil
    bilgileri korunmalıdır.
25. Geçersiz fotoğraf formatları reddedilmelidir.
26. 5 MB üzerindeki fotoğraflar reddedilmelidir.
27. Profil fotoğrafı bulunmadığında varsayılan
    pati ikonu gösterilmelidir.
28. Profil fotoğrafına dokunulduğunda profil
    ekranı açılmalıdır.
29. Fotoğraf seçildiğinde kaydetme işleminden
    önce yükleme yapılmamalıdır.
30. Bilinmeyen kullanıcı rollerinin korumalı
    ekranlara erişimi engellenmelidir.
Testlerde gerçek Supabase bağlantısı kullanma.

Repository bağımlılıkları için sahte test
nesneleri oluştur.

Önceki aşamalarda oluşturulan 42 testin
kapsamını koru.

Başlangıç yönlendirmesi değiştiği için gerekli
widget testlerini yeni yapıya uygun şekilde düzenle.

Mevcut testleri yalnızca başarılı sonuç almak
amacıyla kaldırma.

Aşağıdaki komutları çalıştır.

dart format lib/ test/
flutter analyze
flutter test

Test sonuçlarını ve karşılaşılan hataları raporla.
```
### P-5.11 – E-posta doğrulama sonuç ekranı

```text
Supabase Auth tarafından gönderilen doğrulama
bağlantısı açıldığında kullanıcıyı bilgilendiren
bir web sayfası oluştur.

Sayfayı web-confirmation/index.html dosyasında hazırla.

PatiYuva uygulamasının renk paletini kullan.

Kırık beyaz arka plan, pudra pembesi daire ve
yeşil pati ikonu kullan.

Başarılı doğrulama sonrasında kullanıcıya e-posta
adresinin doğrulandığını ve mobil uygulamadan
giriş yapabileceğini bildir.

Geçersiz veya süresi dolmuş bağlantılarda uygun
hata mesajı göster.

Doğrulama sonucu belirlenemiyorsa başarılı
doğrulama mesajı gösterme.

Sayfa mobil ve masaüstü tarayıcılarla uyumlu olsun.

Doğrulama kodlarını ve oturum bilgilerini ekranda
gösterme veya kalıcı olarak saklama.

Supabase yönlendirme ayarlarının nasıl
yapılandırılacağını açıkla.
Supabase e-posta şablonunda TokenHash kullan.

Doğrulama bağlantısındaki token_hash değerini
URL fragment bölümünden al.

Geçerli bir doğrulama parametresi bulunduğunda
E-posta Adresimi Doğrula butonunu göster.

Kullanıcı butona bastığında Supabase Auth
doğrulama servisine istek gönder.

İşlem sırasında butonu pasif hâle getir.

Yalnızca Supabase doğrulama işlemi başarılı
olduğunda başarı mesajı göster.

Bağlantı hatalarında tekrar deneme imkânı sun.

Supabase publishable key kullan.
Secret key veya service_role anahtarı kullanma.
E-posta doğrulama sayfasını GitHub Pages
üzerinden yayımlanabilecek şekilde hazırla.

GitHub Actions yapılandırmasını
.github/workflows/pages.yml dosyasında oluştur.

Yalnızca web-confirmation klasörünün içeriğini
yayımla.

Yayımlama işlemi manuel olarak başlatılabilsin.

Flutter kaynak kodlarını ve diğer proje
dosyalarını yayımlama kapsamına alma.
```
## Kabul Kriterleri

- AC-5.1 Geçerli bilgilerle kullanıcı kaydı yapılmalıdır.
- AC-5.2 Geçersiz bilgilerle kayıt engellenmelidir.
- AC-5.3 Yeni kullanıcıya user rolü atanmalıdır.
- AC-5.4 Geçerli bilgilerle giriş yapılmalıdır.
- AC-5.5 Hatalı girişte kullanıcı bilgilendirilmelidir.
- AC-5.6 Oturum bilgileri kontrol edilmelidir.
- AC-5.7 Kullanıcı rolüne uygun ekrana yönlendirilmelidir.
- AC-5.8 Profil bilgileri görüntülenebilmelidir.
- AC-5.9 Profil bilgileri güncellenebilmelidir.
- AC-5.10 Profil fotoğrafı yüklenebilmelidir.
- AC-5.11 Kullanıcı kendi rolünü değiştirememelidir.
- AC-5.12 Çıkış sonrasında giriş ekranı açılmalıdır.
- AC-5.13 Yetkisiz erişimler engellenmelidir.
- AC-5.14 Kod analizinde hata bulunmamalıdır.
- AC-5.15 Otomatik testler başarılı olmalıdır.
- AC-5.16 E-posta doğrulama bağlantısı kullanıcıyı
  PatiYuva doğrulama sayfasına yönlendirmelidir.
- AC-5.17 Başarılı doğrulamada kullanıcıya bilgi
  verilmelidir.
- AC-5.18 Geçersiz veya süresi dolmuş bağlantılarda
  uygun hata mesajı gösterilmelidir.
- AC-5.19 Doğrulama bilgileri kalıcı olarak
  saklanmamalıdır.
- AC-5.20 Doğrulama sayfası mobil ve masaüstü
  tarayıcılarla uyumlu olmalıdır.

## Kapsam Dışı

- Sosyal medya hesaplarıyla giriş
- Google ve Apple ile giriş
- SMS doğrulaması
- İki aşamalı doğrulama
- Hayvan listeleme işlemleri
- Diğer modüllerin iş kuralları

## Beklenen Çıktılar

- lib/utils/validators.dart
- lib/repositories/auth_repository.dart
- lib/repositories/profile_repository.dart
- lib/providers/auth_provider.dart
- lib/screens/auth/auth_gate.dart
- lib/screens/auth/login_screen.dart
- lib/screens/auth/register_screen.dart
- lib/screens/profile/profile_screen.dart
- lib/screens/home/role_home_screen.dart
- lib/screens/home/user_home_screen.dart
- lib/screens/home/volunteer_home_screen.dart
- lib/screens/home/veterinarian_home_screen.dart
- lib/screens/home/shelter_manager_home_screen.dart
- supabase/sql/04_storage_policies.sql
- test/validators_test.dart
- test/auth_provider_test.dart
- test/auth_screens_test.dart
- lib/main.dart
- pubspec.yaml
- ios/Runner/Info.plist
- web-confirmation/index.html
- .github/workflows/pages.yml

## İlgili Testler

TC-01, TC-02, TC-03, TC-04, TC-05, TC-06,
TC-33 ve TC-34.