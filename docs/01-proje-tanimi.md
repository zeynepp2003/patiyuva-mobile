# PatiYuva – Hayvan Sahiplendirme ve Barınak Yönetim Sistemi

## 1. Projenin Amacı

PatiYuva, barınaklarda yaşayan hayvanların sahiplendirilmesini
kolaylaştırmak, barınak içerisindeki bakım ve sağlık süreçlerini
düzenlemek ve gönüllü faaliyetlerini yönetmek amacıyla
geliştirilecek bir mobil uygulamadır.

Uygulama, hayvan sahiplenmek isteyen kişiler, gönüllüler,
veterinerler ve barınak yöneticileri arasında merkezi bir
iletişim ve yönetim ortamı sağlayacaktır.

## 2. Problem Tanımı

Hayvan barınaklarında sahiplendirme başvurularının, sağlık
kayıtlarının ve günlük bakım görevlerinin farklı ortamlarda
takip edilmesi bilgi kaybına, işlem gecikmelerine ve koordinasyon
eksikliklerine neden olabilmektedir.

PatiYuva ile bu süreçlerin tek bir mobil uygulama üzerinden
yönetilmesi hedeflenmektedir.

## 3. Hedef Kullanıcılar

- Hayvan sahiplenmek isteyen kullanıcılar
- Barınak gönüllüleri
- Veterinerler
- Barınak yöneticileri

## 4. Proje Kapsamı

### 4.1. Kullanıcı İşlemleri

- Kullanıcı kayıt ve giriş işlemleri
- Profil görüntüleme ve güncelleme
- Hayvanları listeleme, arama ve filtreleme
- Hayvan detaylarını görüntüleme
- Favorilere ekleme ve çıkarma
- Sahiplendirme başvurusu oluşturma
- Başvuru durumunu takip etme
- Hayvan ve kullanıcı uyumluluk değerlendirmesi

### 4.2. Gönüllü İşlemleri

- Bakım görevlerini görüntüleme
- Uygun görevleri üstlenme
- Üstlenilen görevleri tamamlama
- Görev geçmişini görüntüleme

### 4.3. Veteriner İşlemleri

- Hayvanların sağlık bilgilerini görüntüleme
- Muayene ve tedavi kayıtları oluşturma
- Aşı bilgilerini kaydetme ve güncelleme
- Sağlık geçmişini görüntüleme

### 4.4. Barınak Yönetimi

- Hayvan ekleme, güncelleme ve silme
- Sahiplendirme başvurularını değerlendirme
- Başvuruları onaylama veya reddetme
- Gönüllü görevlerini oluşturma ve yönetme
- Barınak bilgilerini güncelleme
- İstatistikleri ve grafikleri görüntüleme

### 4.5. Bildirim Sistemi

- Sahiplendirme başvuru sonuçları
- Gönüllü görev bildirimleri
- Uygulama içi bildirimlerin görüntülenmesi

## 5. Hayvan ve Kullanıcı Uyumluluk Sistemi

Kullanıcının yaşam koşulları ve tercihleri ile hayvanların
bakım ihtiyaçları karşılaştırılarak kural tabanlı bir
uyumluluk puanı hesaplanacaktır.

Değerlendirmede kullanılacak temel kriterler:

- Yaşam alanı
- Bahçe durumu
- Evde çocuk bulunması
- Başka evcil hayvan bulunması
- Günlük bakım için ayrılabilecek zaman
- Hayvan bakım deneyimi

Hesaplanan uyumluluk puanı kullanıcıya öneri amacıyla
sunulacaktır. Nihai sahiplendirme kararı barınak yöneticisi
tarafından verilecektir.

## 6. Kullanılacak Teknolojiler

Mobil uygulama Flutter framework'ü ve Dart programlama dili
kullanılarak geliştirilecektir. Arayüz tasarımında Material 3
bileşenlerinden yararlanılacaktır.

Backend tarafında Supabase, veritabanı olarak PostgreSQL
kullanılacaktır. Kullanıcı giriş ve kayıt işlemleri Supabase Auth
ile gerçekleştirilecektir. Kullanıcıların rollerine göre verilere
erişimi Row Level Security (RLS) kurallarıyla kontrol edilecektir.
Hayvan fotoğrafları Supabase Storage üzerinde saklanacaktır.

Uygulamanın durum yönetiminde ChangeNotifier kullanılacak,
veritabanı işlemleri Repository tasarım kalıbı ile yönetilecektir.

Projenin sürüm kontrolü Git ve GitHub üzerinden sağlanacaktır.

## 7. Geliştirme Yaklaşımı

Proje, Prompt Driven Development (PDD) yaklaşımıyla
geliştirilecektir.

Her modül için geliştirme öncesinde gereksinimler,
iş kuralları, yapay zekâ promptları ve kabul kriterleri
tanımlanacaktır.

Promptlar benzersiz numaralarla kayıt altına alınacak,
üretilen kaynak kodlar ve testler ilgili promptlarla
ilişkilendirilecektir.

## 8. Proje Hedefleri

- En az 15 ilişkili veritabanı tablosu oluşturulması
- En az 15 farklı mobil ekran geliştirilmesi
- Dört farklı kullanıcı rolünün desteklenmesi
- Online veri yönetiminin sağlanması
- Backend seviyesinde yetkilendirme uygulanması
- Responsive ve kullanıcı dostu arayüz geliştirilmesi
- Birim ve widget testlerinin hazırlanması
- PDD dokümantasyonunun güncel tutulması

