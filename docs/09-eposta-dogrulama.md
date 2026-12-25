# 09 – E-posta Doğrulama Yapılandırması

## Amaç

PatiYuva uygulamasına kayıt olan kullanıcıların
e-posta adreslerini doğrulayarak hesaplarını
etkinleştirmelerini sağlamak.

## Kullanılan Teknolojiler

- Supabase Authentication
- Gmail SMTP
- GitHub Pages
- GitHub Actions
- HTML, CSS ve JavaScript

## SMTP Yapılandırması

Supabase Authentication bölümünde özel SMTP
yapılandırması etkinleştirilmiştir.

E-posta gönderimi için Gmail SMTP kullanılmıştır.

- Gönderici adı PatiYuva
- SMTP sunucusu smtp.gmail.com
- Port numarası 465
- Kullanıcı adı gönderici e-posta adresi
- Şifre Google uygulama şifresi

Google hesabında iki adımlı doğrulama
etkinleştirilmiş ve uygulamaya özel şifre
oluşturulmuştur.

SMTP bilgileri Supabase paneli üzerinden
yapılandırılmıştır.

## E-posta Doğrulama Sayfası

Doğrulama sayfası aşağıdaki dosyada bulunmaktadır.

web-confirmation/index.html

Sayfanın yayımlanması için aşağıdaki GitHub
Actions iş akışı oluşturulmuştur.

.github/workflows/pages.yml

Doğrulama sayfası GitHub Pages üzerinden
yayımlanmıştır.

https://zeynepp2003.github.io/patiyuva-mobile/

## E-posta Şablonu

Supabase üzerinde Türkçe kayıt doğrulama
e-postası hazırlanmıştır.

E-posta tasarımında uygulamanın renkleri,
proje adı ve sloganı kullanılmıştır.

Doğrulama bağlantısında Supabase tarafından
oluşturulan TokenHash değeri kullanılmaktadır.

## Kullanıcı Akışı

1. Kullanıcı kayıt formunu doldurur.
2. Sisteme kayıt isteği gönderilir.
3. Kullanıcının e-posta adresine doğrulama
   bağlantısı gönderilir.
4. Kullanıcı e-postadaki bağlantıya tıklar.
5. PatiYuva doğrulama sayfası açılır.
6. Kullanıcı doğrulama butonuna basar.
7. Supabase üzerinden doğrulama gerçekleştirilir.
8. Kullanıcı mobil uygulamadan giriş yapabilir.

## Güvenlik

- SMTP şifresi kaynak kodunda saklanmaz.
- Google uygulama şifresi GitHub'a gönderilmez.
- Gizli Supabase anahtarları istemci
  uygulamasında kullanılmaz.
- Kullanıcı şifreleri kaynak kodunda tutulmaz.

## Manuel Test Sonuçları

Aşağıdaki işlemler Android emülatörü üzerinde
başarıyla test edilmiştir.

- Kullanıcı kaydı
- Doğrulama e-postasının gönderilmesi
- Türkçe e-posta şablonunun görüntülenmesi
- Doğrulama öncesinde girişin engellenmesi
- Doğrulama sayfasının açılması
- E-posta adresinin doğrulanması
- Doğrulama sonrasında başarılı giriş
- Hatalı şifre kontrolü
- Profil bilgilerinin güncellenmesi
- Profil fotoğrafının yüklenmesi ve korunması
- Oturum kalıcılığı
- Oturum kapatma

## Otomatik Test Sonuçları

Flutter analizinde herhangi bir hata
tespit edilmemiştir.

Toplam 118 otomatik test başarıyla
tamamlanmıştır.

## Bilinen Sınırlamalar

Test sırasında doğrulama e-postasının spam
klasörüne düşebildiği gözlemlenmiştir.

Mevcut SMTP yapılandırması eğitim ve
geliştirme amacıyla kullanılmaktadır.
