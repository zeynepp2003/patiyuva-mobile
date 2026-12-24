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
- Telefon numarası yalnızca rakamlardan oluşsun.
- Telefon numarası 10 veya 11 haneli olsun.
- Harf ve özel karakter içeren telefon
  numaralarını reddet.
- Telefon numarasının başındaki ve sonundaki
  boşlukları doğrulamadan önce temizle.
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
- currentEmail

Aşağıdaki işlemleri destekle.

- initialize
- signUp
- signIn
- signOut
- updateProfile
- clearError
- getAvatarUrl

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
Ekran yerleşiminde aşağıdaki kuralları uygula.

- AppBar kullanma.
- SafeArea içerisinde Center kullan.
- Center içerisinde SingleChildScrollView kullan.
- Yatay 24, dikey 32 birim iç boşluk bırak.
- Form ve Column kullan.
- Column için MainAxisSize.min kullan.
- İçerik ekrana sığdığında dikey olarak ortalansın.

Bileşenler arasındaki boşlukları aşağıdaki
şekilde belirle.

- Logo ile PatiYuva başlığı arasında 16 birim
- PatiYuva ile Hoş geldin! arasında 8 birim
- Hoş geldin! ile form arasında 32 birim
- Form alanları arasında 16 birim
- Form ile giriş butonu arasında 24 birim
- Giriş butonu ile kayıt bağlantısı arasında 16 birim

Hoş geldin! metninde 18 yazı boyutu kullan.

Hata mesajını şifre alanının altında ve giriş
butonunun üstünde göster.

Hata mesajında AppColors.error rengini ve
14 yazı boyutunu kullan.

Hesabın yok mu? ve Kayıt Ol bileşenlerini
ortalanmış Wrap içerisinde göster.

Kayıt Ol bağlantısında TextButton kullan.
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
AppBar kullanma.

SafeArea içerisinde Center ve
SingleChildScrollView kullan.

Yatay 24, dikey 32 birim iç boşluk bırak.

Form ve Column kullan.
Column için MainAxisSize.min kullan.

Giriş ekranındaki logo tasarımını aynen koru.

- 100 x 100 boyutunda daire
- AppColors.lightPink arka plan
- Icons.pets ikonu
- İkon boyutu 56
- İkon rengi AppColors.primary

Logo ile Hesap Oluştur başlığı arasında
16 birim boşluk bırak.

Hesap Oluştur başlığında aşağıdaki değerleri kullan.

- Yazı boyutu 28
- FontWeight.bold
- AppColors.textPrimary

Başlık ile ilk form alanı arasında 32 birim
boşluk bırak.

Son form alanı ile Kayıt Ol butonu arasında
24 birim boşluk bırak.

Kayıt Ol butonunun altında 16 birim boşluk bırak.

Zaten hesabın var mı? ve Giriş Yap bileşenlerini
ortalanmış Wrap içerisinde göster.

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
gerekiyorsa AlertDialog göster.

Dialog tasarımı aşağıdaki şekilde olsun.

- Arka plan AppColors.surface
- Icons.mark_email_read_outlined ikonu
- İkon boyutu 48
- İkon rengi AppColors.primary
- Başlık ve açıklama ortalanmış
- barrierDismissible: false

Başlık:

E-postanı doğrula

Açıklama:

Kayıt işlemini tamamlamak için e-posta
adresine gönderilen doğrulama bağlantısını
kontrol et.

TextButton kullanarak Tamam butonu oluştur.

Tamam butonuna basıldığında pencereyi kapat
ve kullanıcıyı giriş ekranına yönlendir.

Bu bilgilendirme için SnackBar kullanma.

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
Ana ekran ve profil ekranında kullanıcı rollerini
aşağıdaki Türkçe karşılıklarla göster.

- user → Kullanıcı
- volunteer → Gönüllü
- veterinarian → Veteriner
- shelter_manager → Barınak Yöneticisi

Rol isimlerini bütün ekranlarda tutarlı kullan.

Henüz geliştirilmeyen ana ekranlar için geçici
ve sade ekranlar oluştur.

lib/screens/home/role_home_screen.dart dosyasında
RoleHomeScreen isimli ortak bir bileşen oluştur.

Bütün kullanıcı rollerinin geçici ana ekranlarında
bu ortak bileşeni kullan.

RoleHomeScreen aşağıdaki parametreleri alsın.

- roleName
- authProvider
- onProfile

Ana ekran tasarımında aşağıdaki kuralları uygula.

- Scaffold kullan.
- Arka plan rengi AppColors.background olsun.
- AppBar kullanma.
- SafeArea kullan.
- İçeriği yatay ve dikey olarak ortala.
- SingleChildScrollView kullan.
- Her yönden 24 birim iç boşluk bırak.
- Column içerisinde MainAxisSize.min kullan.

Ekran bileşenlerini yukarıdan aşağıya aşağıdaki
sırayla yerleştir.

1. 100 x 100 boyutunda dairesel profil fotoğrafı.

2. 20 birim dikey boşluk.

3. PatiYuva başlığı.
   - Yazı boyutu 28
   - FontWeight.bold
   - AppColors.textPrimary

4. 12 birim dikey boşluk.

5. Hoş geldin, {kullanıcının ad soyadı} metni.
   - Yazı boyutu 18
   - FontWeight.w600
   - AppColors.textPrimary
   - Metin ortalanmış olmalı.

6. 12 birim dikey boşluk.

7. Kullanıcı rolünü yuvarlatılmış bir etiket
   içerisinde göster.
   - Arka plan AppColors.lightSage
   - Yazı rengi AppColors.primary
   - FontWeight.w600
   - Yatay iç boşluk 20
   - Dikey iç boşluk 8
   - Köşe yarıçapı 20
   - Rol bilgisinin başına "Rol:" ekleme.

8. 32 birim dikey boşluk.

9. PrimaryButton kullanarak "Profilim" butonu oluştur.
   Butona basıldığında profil ekranını aç.

10. 16 birim dikey boşluk.

11. SecondaryButton kullanarak "Çıkış Yap"
    butonu oluştur.
    Butona basıldığında AuthProvider üzerinden
    oturumu kapat.

Butonları ekranın altına sabitleme.
Bütün bileşenleri aynı Column içerisinde tut.

AuthProvider değişikliklerini ListenableBuilder
ile takip et.

İşlem devam ederken tekrarlanan işlemleri engelle.

Hata oluştuğunda hata mesajını butonların
altında AppColors.error renginde göster.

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

Profil ekranının tasarımında aşağıdaki kuralları uygula.

- Scaffold kullan.
- Arka plan AppColors.background olsun.
- AppBar içerisinde "Profilim" başlığını göster.
- Başlığı centerTitle: true ile ortala.
- Sol üst köşede geri dönüş ikonu bulunsun.
- SafeArea ve SingleChildScrollView kullan.
- Yatay 24, dikey 20 birim iç boşluk bırak.
- Form ve Column kullan.

Ekran bileşenlerini yukarıdan aşağıya aşağıdaki
sırayla yerleştir.

1. Profil fotoğrafı

- 112 x 112 boyutunda dairesel olsun.
- Yatay olarak ortalansın.
- Fotoğraf bulunmadığında AppColors.lightPink
  arka plan üzerinde Icons.pets göster.
- Profil fotoğrafı ve kamera butonunu Stack
  içerisinde oluştur.
- Kamera butonunu Positioned kullanarak fotoğrafın
  sağ alt köşesine yerleştir.
- right: 0 ve bottom: 0 kullan.
- Kamera butonu dairesel ve AppColors.primary
  renginde olsun.
- Icons.photo_camera_outlined kullan.
- İkon boyutu 22 ve rengi AppColors.surface olsun.
- Kamera butonuna basıldığında galeriden
  fotoğraf seçilebilsin.

2. 16 birim dikey boşluk.

3. Kullanıcının kayıtlı ad soyad bilgisi.

- Yazı boyutu 22
- FontWeight.bold
- AppColors.textPrimary
- Yatay olarak ortalanmış

4. 8 birim dikey boşluk.

5. Kullanıcı rolü etiketi.

- AppColors.lightSage arka plan
- AppColors.primary yazı rengi
- FontWeight.w600
- Yatay iç boşluk 20
- Dikey iç boşluk 8
- Köşe yarıçapı 20

Kullanıcı rolünü ayrı bir form alanı olarak
gösterme. Yalnızca etiket içerisinde göster.

6. 28 birim dikey boşluk.

7. Aşağıdaki dört AppTextField bileşenini
belirtilen sırayla oluştur.

- Ad Soyad → Icons.person_outline
- E-posta → Icons.email_outlined
- Telefon Numarası → Icons.phone_outlined
- Şehir → Icons.location_city_outlined

Her alanın solunda ilgili prefixIcon bulunsun.

Form alanları arasında 16 birim dikey boşluk bırak.

E-posta alanında enabled: false kullan.

8. Varsa hata mesajını AppColors.error renginde,
14 yazı boyutunda ve ortalanmış olarak göster.

9. 24 birim dikey boşluk.

10. PrimaryButton ile "Değişiklikleri Kaydet"
butonunu oluştur.

11. 16 birim dikey boşluk.

12. SecondaryButton ile "Çıkış Yap" butonunu oluştur.

13. 16 birim dikey boşluk.

Ad soyad, telefon numarası, şehir ve profil
fotoğrafı düzenlenebilir olsun.

E-posta ve kullanıcı rolü değiştirilemesin.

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

Dosya yolunu kullanıcı kimliğine ve zaman
damgasına göre oluştur.

Aşağıdaki dosya yolu formatını kullan.

$userId/avatar_$timestamp.$extension

Zaman damgası için
DateTime.now().microsecondsSinceEpoch kullan.

Her yeni profil fotoğrafı için benzersiz bir
dosya adı oluştur.

Mevcut fotoğrafın üzerine yazma.
Dosya yükleme işleminde upsert: false kullan.

Fotoğraf yüklemek için uploadBinary metodunu kullan.

JPEG dosyaları için image/jpeg,
PNG dosyaları için image/png MIME türünü kullan.

Dosya formatını yalnızca uzantısına göre belirleme.
Dosyanın başlangıç baytlarını kontrol ederek
JPEG veya PNG olduğunu doğrula.

Boş dosyaların yüklenmesini engelle.

validateAvatar metodunu static olarak tanımla.

Geçerli dosyalar için jpg veya png değerini döndür.
Geçersiz dosyalarda açıklayıcı bir FormatException
fırlat.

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

Profil fotoğrafı güncelleme işlemini aşağıdaki
sırayla gerçekleştir.

1. Oturum açmış kullanıcının kimliğini al.

2. Yeni fotoğraf seçilmişse mevcut profil
   fotoğrafının dosya yolunu sakla.

3. Yeni fotoğrafı doğrula ve benzersiz bir
   dosya adıyla Storage üzerine yükle.

4. Profil bilgilerini ve yeni fotoğraf yolunu
   tek bir veritabanı güncelleme işlemiyle kaydet.

5. Veritabanı güncellemesi başarılı olduğunda
   güncellenmiş UserProfile nesnesini oluştur.

6. Eski fotoğrafın yolu mevcutsa ve yeni
   fotoğrafın yolundan farklıysa eski dosyayı sil.

7. Veritabanı güncellemesi PostgrestException
   ile başarısız olursa yalnızca yeni yüklenen
   fotoğrafı sil ve hatayı üst katmana ilet.

8. Fotoğraf seçilmediğinde avatar_url alanını
   güncelleme isteğine dahil etme.

9. Eski fotoğrafın silinmesi sırasında oluşan
   hata başarılı profil güncellemesini etkilemesin.

Dosya silme işleminden önce dosya yolunun
oturum açmış kullanıcıya ait olduğunu doğrula.

Özel profil fotoğraflarını görüntülemek için
createSignedUrl metodunu kullan.

Geçici erişim bağlantısının geçerlilik süresini
3600 saniye olarak belirle.

Başarılı kayıt sonrasında AuthProvider içerisindeki
profil bilgilerini ve fotoğraf bağlantısını güncelle.

Profil ekranında ve ana ekranda güncel fotoğrafın
görüntülenmesini sağla.

Kullanıcı profil ekranından çıkıp tekrar girdiğinde
kaydedilen fotoğraf görüntülenmeye devam etsin.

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

Aşağıda belirtilen test senaryolarını eksiksiz
uygula.
Her farklı senaryo için bağımsız bir test yaz.

Form doğrulama testleri

test/validators_test.dart

- Geçerli e-posta
- Geçersiz e-posta
- Boş e-posta
- Null e-posta
- Alan adı eksik e-posta
- Yedi karakterli şifre
- Sekiz karakterli şifre
- Sekiz karakterden uzun şifre
- Boş şifre
- Yalnızca boşluk içeren şifre
- Eşleşen şifreler
- Eşleşmeyen şifreler
- Boş şifre tekrarı
- Geçerli ad soyad
- Boş ad soyad
- Yalnızca boşluk içeren ad soyad
- Geçerli şehir
- Boş şehir
- Yalnızca boşluk içeren şehir
- On haneli telefon numarası
- On bir haneli telefon numarası
- Dokuz haneli telefon numarası
- On iki haneli telefon numarası
- Harf içeren telefon numarası
- Boş telefon numarası

AuthProvider testleri

test/auth_provider_test.dart

- Oturum bulunmaması
- Mevcut oturumda profil ve rol yüklenmesi
- Profil yükleme hatasının yönetilmesi
- Başarısız profil yüklemenin tekrar denenmesi
- Oturum sona erdiğinde bilgilerin temizlenmesi
- Başarılı girişte kullanıcı bilgilerinin alınması
- Hatalı girişte Türkçe hata mesajı oluşturulması
- Giriş tamamlandığında yüklenme durumunun kapanması
- Aynı anda iki giriş işleminin engellenmesi
- Hata mesajının temizlenmesi
- Başarılı kayıtta oturum oluştuğunda profil yüklenmesi
- E-posta doğrulaması gerektiğinde oturum açılmaması
- Profil bilgilerinin güncellenmesi
- Güncelleme sonrasında mevcut rolün korunması
- Başarısız güncellemede eski bilgilerin korunması
- Güncelleme sonrasında kullanıcı kimliğinin korunması
- Geçersiz fotoğraf formatının reddedilmesi
- 5 MB üzerindeki fotoğrafın reddedilmesi
- Boş fotoğraf dosyasının reddedilmesi
- JPEG dosya imzasının kabul edilmesi
- PNG dosya imzasının kabul edilmesi
- Fotoğraf yokken erişim bağlantısı oluşturulmaması
- Kaydedilen fotoğraf yolunun profile yansıması
- Çıkış sonrasında oturum bilgilerinin temizlenmesi

Widget testleri

test/auth_screens_test.dart

- Oturum yokken giriş ekranının gösterilmesi
- Boş bilgilerle giriş yapılmasının engellenmesi
- Hatalı girişte hata mesajının gösterilmesi
- Başarılı giriş sonrasında ana ekranın açılması
- Giriş ekranından kayıt ekranına geçiş
- Kayıt ekranında altı form alanının bulunması
- Kayıt ekranından giriş ekranına dönüş
- Geçersiz kayıt bilgilerinde istek gönderilmemesi
- E-posta doğrulaması gerektiğinde bilgilendirme
- user rolünün UserHomeScreen ekranına yönlendirilmesi
- volunteer rolünün VolunteerHomeScreen ekranına
  yönlendirilmesi
- veterinarian rolünün VeterinarianHomeScreen
  ekranına yönlendirilmesi
- shelter_manager rolünün ShelterManagerHomeScreen
  ekranına yönlendirilmesi
- Bilinmeyen rolün korumalı ekranlara erişememesi
- Çıkış sonrasında giriş ekranının gösterilmesi
- Profil ekranında kullanıcı bilgilerinin gösterilmesi
- E-postanın salt okunur olması ve rol seçimi bulunmaması
- Değişiklik yokken kaydet butonunun pasif olması
- Değişiklik yapıldığında kaydet butonunun aktif olması
- Eski değer geri yazıldığında butonun pasif olması
- Profil değişikliklerinin kaydedilmesi
- Kaydedilmemiş değişikliklerde uyarı gösterilmesi
- Düzenlemeye devam edildiğinde değişikliklerin korunması
- Değişiklikler silindiğinde kayıtlı bilgilerin korunması
- Fotoğraf bulunmadığında pati ikonunun gösterilmesi
- Ana ekrandaki profil fotoğrafına dokunulduğunda
  profil ekranının açılması
- Fotoğraf seçildiğinde kaydetmeden yükleme yapılmaması

Fotoğraf seçimi testlerinde gerçek cihaz galerisine
bağımlılık oluşturma.

ProfileScreen constructor üzerinden isteğe bağlı
pickImage fonksiyonu alabilsin.

Testlerde sahte fotoğraf seçme fonksiyonu kullan.

Dört farklı kullanıcı rolünün yönlendirmesini
birbirinden bağımsız test et.

Aynı senaryoyu tekrar eden testler oluşturma.

Beklenen minimum test dağılımı aşağıdaki gibi olsun.

- Form doğrulama testleri 25
- AuthProvider testleri 24
- Kimlik doğrulama ve profil widget testleri 27
- Önceki aşamalardan korunan testler 42

Toplam en az 118 anlamlı test oluştur.

Test sayısına ulaşmak amacıyla gereksiz veya
aynı davranışı tekrarlayan testler yazma.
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
HTML, CSS ve JavaScript kodlarını aynı index.html
dosyası içerisinde oluştur.

Harici tasarım kütüphanesi kullanma.

Sayfa tasarımında aşağıdaki değerleri kullan.

- Sayfa arka planı #FFFAF7
- Ana metin rengi #263D32
- Ana yeşil renk #456B58
- İkincil metin rengi #5F7066
- Pudra pembesi #FCE8EE
- Başarı rengi #38734D
- Hata rengi #B3261E

Sayfanın ortasında beyaz bir kart oluştur.

- Maksimum genişlik 440px
- Genişlik %100
- Köşe yarıçapı 28px
- İç boşluk 44px 28px
- Kenarlık 1px solid #E5E7E5
- Hafif gölge

Kart içeriğini yatay olarak ortala.

Bileşenleri aşağıdaki sırayla yerleştir.

1. 100 x 100 piksel pudra pembesi daire
2. Daire içerisinde 58px yeşil SVG pati ikonu
3. 30px kalın PatiYuva başlığı
4. 21px E-posta Doğrulama başlığı
5. 16px açıklama metni
6. E-posta Adresimi Doğrula butonu
7. Yatay ayırıcı çizgi
8. Her pati bir yuva hak eder. metni

Doğrulama butonu tam genişlikte olsun.

- Arka plan #456B58
- Beyaz yazı
- Yazı boyutu 16px
- Köşe yarıçapı 16px
- İç boşluk 17px

480px ve altındaki ekranlar için responsive
CSS kuralları oluştur.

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
Doğrulama işlemini JavaScript fetch API ile
gerçekleştir.

Supabase /auth/v1/verify adresine POST
isteği gönder.

İstek gövdesinde token_hash ve type alanlarını
kullan. type değeri email olsun.

İstek başlığında Content-Type application/json
ve apikey olarak publishable key kullan.

credentials değerini omit, cache değerini
no-store olarak belirle.

Başarılı HTTP yanıtında result.user.email_confirmed_at
alanının dolu olduğunu kontrol et.

Bu alan bulunmuyorsa başarı mesajı gösterme.

Aşağıdaki durumları ayrı ayrı yönet.

- Başarılı doğrulama
- Geçersiz bağlantı
- Süresi dolmuş bağlantı
- Doğrulama sonucunun alınamaması
- İnternet bağlantısı hatası
- Doğrulama parametresinin bulunmaması

Doğrulama sırasında buton metni
"Doğrulanıyor..." olsun.

Başarılı doğrulamada aşağıdaki başlığı göster.

"E-posta adresiniz doğrulandı!"

Bağlantı hatasında "Tekrar Dene" butonunu göster.

otp_expired hata kodunu özel olarak yönet.

Token değerini okuduktan sonra history.replaceState
kullanarak tarayıcının adres çubuğundan temizle.

Başarılı doğrulama sonrasında bellekteki token
değerini temizle.

Token veya oturum bilgilerini localStorage,
sessionStorage veya console içerisinde saklama.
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
GitHub Actions workflow yapılandırmasında
aşağıdaki kuralları uygula.

- workflow_dispatch tetikleyicisini kullan.
- Otomatik push tetikleyicisi oluşturma.
- Yalnızca main dalından yayımlamaya izin ver.
- ubuntu-latest kullan.
- Environment adı github-pages olsun.

Gerekli izinleri aşağıdaki şekilde tanımla.

- contents: read
- pages: write
- id-token: write

Aşağıdaki GitHub Actions bileşenlerini kullan.

- actions/checkout@v6
- actions/configure-pages@v5
- actions/upload-pages-artifact@v4
- actions/deploy-pages@v4

Artifact yolu ./web-confirmation olsun.

Concurrency group değeri pages olsun.
cancel-in-progress değeri false olsun.

GitHub Pages yayımlama işlemini otomatik
olarak gerçekleştirme.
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