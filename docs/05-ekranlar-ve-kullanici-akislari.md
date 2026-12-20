# PatiYuva – Ekranlar ve Kullanıcı Akışları

Bu dokümanda uygulamada yer alacak mobil ekranlar,
ekranların içerikleri ve kullanıcıların gerçekleştirebileceği
işlemler tanımlanmıştır.

Uygulama toplam 22 temel ekrandan oluşacaktır.
Kullanıcıların erişebileceği ekranlar rollerine göre
belirlenecektir.

## 1. Ortak Ekranlar

### S-01 Giriş Ekranı

- Uygulama logosu ve adı
- E-posta alanı
- Şifre alanı
- Şifre gösterme ve gizleme butonu
- Giriş Yap butonu
- Kayıt Ol bağlantısı

Başarılı giriş sonrasında kullanıcı rolüne uygun
ana sayfaya yönlendirilir. Hatalı giriş durumunda
uyarı mesajı gösterilir.

### S-02 Kayıt Ekranı

- Ad soyad
- E-posta
- Telefon numarası
- Şehir
- Şifre ve şifre tekrarı
- Kayıt Ol butonu
- Giriş ekranına dönüş bağlantısı

Yeni kayıt olan kişiler varsayılan olarak kullanıcı
rolüne sahip olacaktır. Yetkili roller kayıt ekranından
seçilemeyecektir.

## 2. Kullanıcı Ekranları

### S-03 Ana Sayfa

- Kullanıcıya özel karşılama mesajı
- Arama alanı
- Hayvan türü kategorileri
- Son eklenen hayvanlar
- Uyumluluk testi yönlendirmesi
- Bildirim simgesi

Hayvan kartına dokunulduğunda hayvan detay ekranı
açılır. Tümünü Gör seçeneği keşfet ekranına yönlendirir.

### S-04 Hayvan Keşfet

Sahiplendirilmeye uygun hayvanlar kartlar halinde
listelenir.

- İsme göre arama
- Tür, yaş ve cinsiyet filtreleri
- Filtreleri temizleme
- Hayvan fotoğrafı, adı ve yaşı
- Favorilere ekleme butonu

Arama sonucunda hayvan bulunamazsa kullanıcıya
bilgilendirme mesajı gösterilir.

### S-05 Hayvan Detay

- Hayvan fotoğrafları
- Ad, tür, ırk, yaş ve cinsiyet
- Hayvanın açıklaması
- Bakım ihtiyaçları
- Barınak bilgileri
- Favori butonu
- Uyumluluğu Kontrol Et butonu
- Sahiplenme Başvurusu Yap butonu

### S-06 Favorilerim

Kullanıcının favorilerine eklediği hayvanlar listelenir.

Kullanıcı hayvanı favorilerinden çıkarabilir veya
detay ekranına geçebilir.

### S-07 Sahiplendirme Başvurusu

- Başvurulan hayvanın bilgileri
- Kullanıcının profil ve iletişim bilgileri
- Sahiplenme gerekçesi
- Başvuru onay kutusu
- Başvuruyu Gönder butonu

Başarılı işlem sonrasında başvuru beklemede durumuyla
kaydedilir ve Başvurularım ekranı açılır.

### S-08 Başvurularım

Kullanıcının oluşturduğu başvurular tarih sırasına
göre listelenir.

Her başvuruda hayvan adı, fotoğrafı, başvuru tarihi
ve başvuru durumu gösterilir.

Başvuru durumları:

- Beklemede
- Onaylandı
- Reddedildi

### S-09 Uyumluluk Testi

Kullanıcı aşağıdaki konulara ilişkin soruları cevaplar.

- Yaşam alanı
- Bahçe durumu
- Evde çocuk bulunması
- Başka evcil hayvan bulunması
- Günlük ayırabileceği süre
- Hayvan bakım deneyimi

Test, hayvan detay ekranından açıldığında seçili hayvan
üzerinden ilerler. Ana sayfadan açıldığında kullanıcı
önce bir hayvan seçer.

Cevaplar kaydedildikten sonra uyumluluk puanı hesaplanır.

### S-10 Uyumluluk Sonucu

- Seçilen hayvanın fotoğrafı ve adı
- Yüzdelik uyumluluk puanı
- Dairesel ilerleme göstergesi
- Uyumlu kriterler
- Dikkat edilmesi gereken bakım ihtiyaçları
- Başvuru Yap butonu
- Testi Tekrarla butonu

Uyumluluk sonucu bilgilendirme amacıyla gösterilir.
Düşük puan başvuru yapılmasını engellemez.

## 3. Gönüllü Ekranları

### S-11 Gönüllü Ana Sayfası

- Gönüllünün adı
- Bağlı olduğu barınaklar
- Uygun bakım görevleri
- Aktif görev sayısı
- Tamamlanan görev sayısı

Göreve dokunulduğunda görev detay ekranı açılır.

### S-12 Görev Detay

- Görev başlığı
- Görev açıklaması
- Görev tarihi
- Barınak bilgileri
- İlgili hayvan bilgileri
- Görevi Üstlen butonu
- Görevi Tamamla butonu

Görevin durumuna ve kullanıcıya göre uygun işlem
butonu gösterilir.

### S-13 Görevlerim

Gönüllünün görevleri iki sekmede listelenir.

- Aktif görevler
- Tamamlanan görevler

Gönüllü aktif görevlerinden birini seçerek
detay ekranına geçebilir.

## 4. Veteriner Ekranları

### S-14 Veteriner Ana Sayfası

- Görevli olunan barınaklar
- Hayvan arama alanı
- Hayvan listesi
- Yaklaşan aşılar
- Tedavi altındaki hayvanlar

Veteriner hayvan seçerek sağlık kayıtlarına
ve aşı bilgilerine ulaşabilir.

### S-15 Sağlık Kayıtları

- Hayvanın temel bilgileri
- Muayene geçmişi
- Teşhis bilgileri
- Tedavi bilgileri
- Veteriner notları
- Yeni Kayıt Ekle butonu
- Kayıt Düzenle seçeneği

Yeni kayıt ve düzenleme işlemleri form üzerinden
gerçekleştirilir.

### S-16 Aşı Yönetimi

- Hayvanın aşı geçmişi
- Aşı adı
- Uygulama tarihi
- Sonraki aşı tarihi
- Açıklama
- Aşı Ekle butonu
- Aşı Düzenle seçeneği

## 5. Barınak Yöneticisi Ekranları

### S-17 Yönetici Paneli

- Toplam hayvan sayısı
- Sahiplendirilen hayvan sayısı
- Bekleyen başvuru sayısı
- Bekleyen görev sayısı
- Barınak doluluk oranı
- Hayvan durumlarını gösteren grafik
- Barınak bilgilerini düzenleme seçeneği

Yönetici panelinden hayvan, başvuru ve görev
yönetimi ekranlarına geçiş sağlanır.

### S-18 Hayvan Yönetimi

- Barınağa kayıtlı hayvanların listesi
- Arama ve filtreleme
- Hayvan Ekle butonu
- Hayvan Düzenle seçeneği
- Hayvan Sil seçeneği
- Fotoğraf yükleme
- Bakım ihtiyaçlarını düzenleme

Silme işleminden önce kullanıcıdan onay alınır.
İlişkili geçmiş kayıtları bulunan hayvanların
silinmesi engellenir.

### S-19 Başvuru Yönetimi

Barınağa yapılan sahiplendirme başvuruları
durumlarına göre filtrelenebilir.

- Başvuran kişinin bilgileri
- Başvurulan hayvan
- Başvuru tarihi
- Sahiplenme gerekçesi
- Başvuruyu Onayla butonu
- Başvuruyu Reddet butonu

Başvuru sonuçlandırıldığında ilgili kullanıcıya
uygulama içi bildirim gönderilir.

### S-20 Görev Yönetimi

- Bakım görevlerinin listesi
- Görev oluşturma
- Görev düzenleme
- Görev silme
- Görev durumunu görüntüleme
- Görevi üstlenen gönüllüyü görüntüleme

## 6. Bildirim ve Profil Ekranları

### S-21 Bildirimler

Kullanıcının bildirimleri en yeniden en eskiye
doğru listelenir.

Her bildirimde başlık, mesaj, tarih ve okunma
durumu gösterilir.

Bildirime dokunulduğunda okundu olarak işaretlenir.

### S-22 Profil ve Ayarlar

- Profil fotoğrafı
- Ad soyad
- E-posta adresi
- Telefon numarası
- Şehir
- Kullanıcı rolü
- Profil bilgilerini düzenleme
- Çıkış Yap butonu

Kullanıcı kendi rolünü değiştiremez.

## 7. Navigasyon Yapısı

Her kullanıcı rolü için alt navigasyon menüsü
farklı olacaktır.

### Kullanıcı

- Ana Sayfa
- Keşfet
- Favorilerim
- Başvurularım
- Profil

### Gönüllü

- Ana Sayfa
- Görevlerim
- Bildirimler
- Profil

### Veteriner

- Ana Sayfa
- Bildirimler
- Profil

### Barınak Yöneticisi

- Panel
- Hayvanlar
- Başvurular
- Görevler
- Profil

Bildirim ekranına tüm roller kendi ana sayfalarında
bulunan bildirim simgesinden ulaşabilecektir.

## 8. Genel Ekran Davranışları

- Veri yüklenirken yükleme göstergesi gösterilecektir.
- Veri bulunamadığında açıklayıcı bir mesaj gösterilecektir.
- Hata durumunda tekrar deneme seçeneği sunulacaktır.
- Form alanlarında gerekli doğrulamalar yapılacaktır.
- Başarılı ve başarısız işlemlerde kullanıcıya geri
  bildirim verilecektir.
- Yetkisiz ekranlara erişim engellenecektir.
- Ekranlar farklı telefon boyutlarına uyum sağlayacaktır.