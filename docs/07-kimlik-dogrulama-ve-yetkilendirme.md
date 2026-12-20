# PatiYuva – Kimlik Doğrulama ve Yetkilendirme

## 1. Kimlik Doğrulama (Authentication)

Uygulamada kullanıcıların kayıt, giriş ve çıkış işlemleri
Supabase Auth üzerinden gerçekleştirilecektir.

Kullanıcılar e-posta adresleri ve şifreleri ile sisteme
kayıt olabilecek ve giriş yapabilecektir.

Kayıt sırasında aşağıdaki bilgiler alınacaktır.

- Ad soyad
- E-posta adresi
- Telefon numarası
- Şehir
- Şifre
- Şifre tekrarı

Kullanıcı şifreleri uygulamanın kendi veritabanı
tablolarında saklanmayacaktır.

Başarılı kayıt sonrasında kullanıcıya ait profil
kaydı profiles tablosunda oluşturulacaktır.

## 2. Giriş ve Oturum Yönetimi

Kullanıcı giriş yaptığında kimlik bilgileri Supabase
Auth tarafından doğrulanacaktır.

Başarılı giriş sonrasında kullanıcının rol bilgisi
profiles tablosundan alınarak ilgili ana sayfaya
yönlendirme yapılacaktır.

Uygulama yeniden açıldığında mevcut oturum kontrol
edilecektir. Geçerli bir oturum bulunması durumunda
kullanıcının tekrar giriş yapması gerekmeyecektir.

Çıkış işlemi gerçekleştirildiğinde oturum sonlandırılacak
ve kullanıcı giriş ekranına yönlendirilecektir.

## 3. Rol Bazlı Yetkilendirme (Authorization)

Sistemde dört farklı kullanıcı rolü bulunacaktır.

Yeni kayıt olan kişilere varsayılan olarak kullanıcı
rolü atanacaktır. Gönüllü, veteriner ve barınak yöneticisi
rolleri yetkili kişiler tarafından atanacaktır.

Kullanıcılar kendi rollerini değiştiremeyecektir.

### 3.1. Kullanıcı (user)

- Hayvanları listeleyebilir ve detaylarını inceleyebilir.
- Hayvanları favorilerine ekleyebilir ve çıkarabilir.
- Sahiplendirme başvurusu oluşturabilir.
- Kendi başvurularını görüntüleyebilir.
- Uyumluluk testini gerçekleştirebilir.
- Kendi profil bilgilerini güncelleyebilir.
- Kendi bildirimlerini görüntüleyebilir.

### 3.2. Gönüllü (volunteer)

- Üyesi olduğu barınakların görevlerini görüntüleyebilir.
- Uygun görevleri üstlenebilir.
- Kendi üstlendiği görevleri tamamlayabilir.
- Görev geçmişini görüntüleyebilir.
- Kendi profil ve bildirimlerini yönetebilir.

### 3.3. Veteriner (veterinarian)

- Görevli olduğu barınaklardaki hayvanları görüntüleyebilir.
- Hayvanların sağlık geçmişini inceleyebilir.
- Muayene ve tedavi kayıtları oluşturabilir.
- Sağlık kayıtlarını güncelleyebilir.
- Aşı kayıtlarını oluşturabilir ve düzenleyebilir.
- Yaklaşan aşı tarihlerini görüntüleyebilir.
- Kendi profil ve bildirimlerini yönetebilir.

### 3.4. Barınak Yöneticisi (shelter_manager)

- Sorumlu olduğu barınağın bilgilerini güncelleyebilir.
- Hayvan kayıtlarını oluşturabilir, düzenleyebilir
  ve uygun koşullarda silebilir.
- Sahiplendirme başvurularını inceleyebilir.
- Başvuruları onaylayabilir veya reddedebilir.
- Gönüllü görevlerini oluşturabilir ve yönetebilir.
- Barınak istatistiklerini görüntüleyebilir.
- Kendi profil ve bildirimlerini yönetebilir.

## 4. Veritabanı Güvenliği

Veritabanı erişimlerinde Supabase Row Level Security
(RLS) politikaları kullanılacaktır.

Her tablo için okuma, ekleme, güncelleme ve silme
izinleri kullanıcı rolüne ve kayıt sahipliğine göre
belirlenecektir.

- Kullanıcılar başka kullanıcıların kişisel
  bilgilerini değiştiremeyecektir.
- Kullanıcılar yalnızca kendi favorilerini yönetebilecektir.
- Başvurulara başvuru sahibi ve ilgili barınağın
  yöneticisi erişebilecektir.
- Gönüllüler başka gönüllülerin görevlerini
  tamamlayamayacaktır.
- Veterinerler görevli olmadıkları barınakların
  sağlık kayıtlarına erişemeyecektir.
- Barınak yöneticileri başka barınaklara ait
  kayıtları değiştiremeyecektir.
- Kullanıcılar yalnızca kendi bildirimlerini
  görüntüleyebilecektir.

Yetki kontrolleri hem mobil uygulama hem de
veritabanı seviyesinde uygulanacaktır.

## 5. Form Doğrulama Kuralları

- Zorunlu alanlar boş bırakılamaz.
- E-posta adresi geçerli formatta olmalıdır.
- Şifre en az 8 karakterden oluşmalıdır.
- Şifre ve şifre tekrarı aynı olmalıdır.
- Telefon numarası geçerli formatta olmalıdır.
- Aynı e-posta adresiyle ikinci bir hesap oluşturulamaz.

## 6. Hata Yönetimi

Kimlik doğrulama ve yetkilendirme işlemlerinde
oluşabilecek hatalar kullanıcıya Türkçe ve anlaşılır
mesajlarla bildirilecektir.

Örnek hata mesajları:

- E-posta adresi veya şifre hatalı.
- Lütfen zorunlu alanları doldurunuz.
- Şifreler eşleşmiyor.
- Bu işlemi gerçekleştirme yetkiniz bulunmamaktadır.
- İnternet bağlantınızı kontrol ediniz.

Başarısız işlemlerde kullanıcıya tekrar deneme
imkanı sunulacaktır.