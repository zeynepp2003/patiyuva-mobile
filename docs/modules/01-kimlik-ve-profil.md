# Kimlik Doğrulama ve Profil Modülü

## 1. Amaç

Kullanıcıların sisteme kayıt olmasını, giriş yapmasını,
oturumlarını yönetmesini ve kişisel bilgilerini
güncellemesini sağlamak.

## 2. İlgili Gereksinimler

FR-01, FR-02, FR-03, FR-04, FR-05, FR-06

## 3. İlgili Ekranlar

- S-01 Giriş
- S-02 Kayıt
- S-22 Profil ve Ayarlar

## 4. Kullanılacak Tablolar

- auth.users
- profiles
- roles
- shelter_members

## 5. Kayıt İşlemi

Kullanıcıdan ad soyad, e-posta, telefon numarası,
şehir, şifre ve şifre tekrarı bilgileri alınır.

1. Form alanları doğrulanır.
2. Şifrelerin eşleşmesi kontrol edilir.
3. Supabase Auth üzerinden hesap oluşturulur.
4. Kullanıcıya ait profil kaydı oluşturulur.
5. Varsayılan olarak user rolü atanır.
6. E-posta doğrulaması gerekiyorsa kullanıcı
   bilgilendirilir.

## 6. Giriş İşlemi

1. Kullanıcı e-posta ve şifresini girer.
2. Girilen bilgiler doğrulanır.
3. Supabase Auth üzerinden giriş yapılır.
4. Kullanıcının profil ve rol bilgileri alınır.
5. Kullanıcı ilgili ana sayfaya yönlendirilir.

Rol bazlı yönlendirmeler:

- user → S-03 Kullanıcı Ana Sayfası
- volunteer → S-11 Gönüllü Ana Sayfası
- veterinarian → S-14 Veteriner Ana Sayfası
- shelter_manager → S-17 Yönetici Paneli

## 7. Profil İşlemleri

Kullanıcı aşağıdaki bilgilerini güncelleyebilir.

- Ad soyad
- Telefon numarası
- Şehir
- Profil fotoğrafı

E-posta adresi ve kullanıcı rolü profil ekranında
salt okunur olarak gösterilir.

Profil fotoğrafları Supabase Storage üzerinde saklanır.

## 8. İş Kuralları

- Zorunlu alanlar boş bırakılamaz.
- Şifre en az 8 karakter olmalıdır.
- E-posta adresi geçerli formatta olmalıdır.
- Şifre ve şifre tekrarı eşleşmelidir.
- Her kullanıcıya ait tek bir profil bulunmalıdır.
- Kullanıcı kendi rolünü değiştiremez.
- Kullanıcı başka bir kullanıcının profilini
  güncelleyemez.
- Oturumu bulunmayan kullanıcı korumalı
  ekranlara erişemez.

## 9. Hata Durumları

- Geçersiz e-posta adresi
- Hatalı giriş bilgileri
- Eksik form alanları
- Şifrelerin eşleşmemesi
- İnternet bağlantısının bulunmaması
- Profil bilgilerinin alınamaması

Hata durumunda kullanıcıya açıklayıcı bir mesaj
gösterilir ve uygun durumlarda tekrar deneme
imkânı sağlanır.

## 10. İlgili Test Senaryoları

TC-01, TC-02, TC-03, TC-04, TC-05, TC-06,
TC-33 ve TC-34

## 11. Kabul Kriterleri

- Geçerli bilgilerle kullanıcı hesabı oluşturulmalıdır.
- Hatalı bilgilerle giriş yapılamamalıdır.
- Kullanıcı rolüne uygun ekrana yönlendirilmelidir.
- Güncellenen profil bilgileri kalıcı olmalıdır.
- Çıkış sonrasında giriş ekranı açılmalıdır.
- Yetkisiz profil değişiklikleri engellenmelidir.