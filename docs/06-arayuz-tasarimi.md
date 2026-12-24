# 06 – Arayüz Tasarımı

## 1. Amaç

Bu dokümanda PatiYuva mobil uygulamasında kullanılacak
renkler, yazı stilleri, ortak arayüz bileşenleri ve
ekranların genel tasarım özellikleri açıklanmaktadır.

Uygulamanın bütün ekranlarında tutarlı, sade ve
kullanımı kolay bir arayüz oluşturulması amaçlanmıştır.

## 2. Genel Tasarım Yaklaşımı

PatiYuva uygulamasında Material 3 kullanılacaktır.
Uygulamanın hayvan sahiplendirme amacı dikkate alınarak
sıcak ve doğal renkler tercih edilmiştir.

Ana renk olarak adaçayı yeşili, yardımcı renk olarak
pudra pembesi kullanılacaktır. Arka plan renginde
kırık beyaz tercih edilmiştir.

Hayvan fotoğraflarının ön planda olması ve kullanıcıların
aradıkları bilgilere kolayca ulaşabilmesi hedeflenmektedir.

Tasarımda aşağıdaki özelliklere dikkat edilecektir.

- Sade ve anlaşılır ekranlar
- Yuvarlatılmış kartlar ve butonlar
- Okunabilir yazı boyutları
- Ekranlar arasında tutarlı boşluklar
- Pastel renklerin dengeli kullanımı
- Farklı ekran boyutlarına uyumlu yerleşimler
- Tekrar kullanılabilir arayüz bileşenleri

Uygulamanın arayüz dili Türkçe olacaktır.

## 3. Renkler

Uygulamanın farklı ekranlarında renk tutarlılığını
sağlamak için renkler lib/theme/app_colors.dart
dosyasında AppColors sınıfı içerisinde tanımlanacaktır.

### Ana renkler

- Koyu adaçayı yeşili (#456B58)
- Adaçayı yeşili (#A8C3A0)
- Açık adaçayı yeşili (#E6F0E3)

Koyu adaçayı yeşili ana işlem butonlarında ve aktif
navigasyon öğelerinde kullanılacaktır. Açık yeşil
tonları arama alanlarında, kategori seçimlerinde ve
yardımcı tasarım öğelerinde tercih edilecektir.

### Yardımcı renkler

- Pudra pembesi (#F3C6D3)
- Açık pudra pembesi (#FCE8EE)
- Koyu gül pembesi (#A44162)

Pudra pembesi hayvan kartlarında ve filtreleme
butonlarında kullanılacaktır. Favorilere eklenen
hayvanların kalp ikonlarında koyu gül pembesi
tercih edilecektir.

### Arka plan ve metin renkleri

- Genel arka plan (#FFFAF7)
- Kart ve form arka planı (#FFFFFF)
- Başlık ve ana metin rengi (#263D32)
- İkincil metin rengi (#5F7066)
- Kenarlık ve ayırıcı rengi (#E5E7E5)

### İşlem durumlarını belirten renkler

- Başarılı işlemler (#38734D)
- Hata mesajları (#B3261E)
- Uyarı mesajları (#946200)

Durumların anlaşılabilmesi için renklerle birlikte
metin veya ikon da kullanılacaktır.

## 4. Yazı Tipleri ve Boyutları

Uygulamanın ilk sürümünde Flutter'ın platforma uygun
varsayılan yazı tipi kullanılacaktır. Türkçe karakterlerin
doğru görüntülenmesine dikkat edilecektir.

Yazı boyutları ve kalınlıkları aşağıdaki şekilde
belirlenmiştir.

- Büyük ekran başlıkları 28, FontWeight.w700
- Ekran başlıkları 24, FontWeight.w700
- Bölüm başlıkları 20, FontWeight.w600
- Kart başlıkları 18, FontWeight.w600
- Normal metinler 16, FontWeight.w400
- Buton metinleri 16, FontWeight.w600
- Yardımcı metinler 14, FontWeight.w400
- Küçük açıklamalar 12, FontWeight.w400

Ortak metin stilleri lib/theme/app_theme.dart
dosyasında tanımlanacaktır.

## 5. Boyutlar ve Boşluklar

Ekranlar arasında görsel bütünlük sağlamak için
ortak ölçüler kullanılacaktır. Ölçüler Flutter
mantıksal piksel birimine göre belirlenmiştir.

### Boşluklar

- Çok küçük boşluk 4
- Küçük boşluk 8
- Orta boşluk 12
- Standart boşluk 16
- Ekranın sağ ve sol boşlukları 20
- Bölümler arası boşluk 24
- Büyük boşluk 32

### Bileşen boyutları

- Ana buton minimum yüksekliği 52
- Form alanı minimum yüksekliği 56
- Kart köşe yarıçapı 20
- Buton köşe yarıçapı 16
- Form alanı köşe yarıçapı 16
- Standart ikon boyutu 24
- Minimum dokunma alanı 48 x 48

Ekran boyutuna ve içeriğe göre gerekli durumlarda
esnek yerleşimler kullanılacaktır.

## 6. Ortak Arayüz Bileşenleri

Birden fazla ekranda kullanılan arayüz bileşenleri
lib/widgets/ klasörü içerisinde ayrı dosyalarda
oluşturulacaktır.

### 6.1. Ana Buton

Giriş yapma, kayıt olma, başvuru oluşturma ve
kaydetme gibi temel işlemlerde kullanılacaktır.

- Koyu adaçayı yeşili arka plan
- Beyaz yazı
- 16 birim köşe yarıçapı
- Minimum 52 birim yükseklik
- Kullanılabilir yatay genişliği dolduran yapı

İşlem devam ederken buton üzerinde yüklenme
göstergesi bulunacak ve aynı işlemin tekrar
başlatılması engellenecektir.

### 6.2. İkincil Buton

İptal etme, geri dönme ve alternatif işlemler
için kullanılacaktır.

- Beyaz veya şeffaf arka plan
- Koyu adaçayı yeşili kenarlık
- Koyu adaçayı yeşili yazı
- 16 birim köşe yarıçapı

### 6.3. Metin Giriş Alanları

Giriş, kayıt, profil düzenleme ve diğer form
ekranlarında ortak metin giriş alanları kullanılacaktır.

- Beyaz arka plan
- Açık gri kenarlık
- 16 birim köşe yarıçapı
- Odaklanıldığında koyu adaçayı yeşili kenarlık
- Hata durumunda kırmızı kenarlık
- Alanın altında doğrulama mesajı
- Gerektiğinde başlangıç ve bitiş ikonları

Şifre alanlarında kullanıcıya şifreyi gösterme
ve gizleme seçeneği sunulacaktır.

### 6.4. Hayvan Kartları

Hayvan listeleme ekranında her hayvan için ayrı
bir kart oluşturulacaktır.

Kart üzerinde aşağıdaki bilgiler yer alacaktır.

- Hayvan fotoğrafı
- Hayvan adı
- Yaş bilgisi
- Cinsiyet bilgisi
- Bulunduğu şehir
- Favori butonu

Kartın üst bölümünde hayvan fotoğrafı, alt bölümünde
ise hayvana ait bilgiler bulunacaktır.

Kartların köşe yarıçapı 20 birim olacaktır.
Kart yüzeyinde beyaz, bilgi alanında açık pudra
pembesi kullanılacaktır. Kartlara hafif gölge
uygulanacaktır.

Fotoğrafların kart alanına uygun yerleştirilmesi
için BoxFit.cover kullanılacaktır.

Fotoğraf bulunmadığı durumlarda pati ikonu
içeren bir görsel alan gösterilecektir.

Favori butonu fotoğrafın sağ üst köşesinde
bulunacaktır. Favorilere eklenen hayvanlarda
dolu ve koyu gül pembesi kalp ikonu kullanılacaktır.

### 6.5. Arama ve Filtreleme

Hayvanların kolay bulunabilmesi için listeleme
ekranının üst bölümünde arama alanı bulunacaktır.

Arama alanında açık adaçayı yeşili arka plan
ve yuvarlatılmış köşeler kullanılacaktır.

Sol tarafta arama ikonu, sağ tarafta girilen
metni temizleme seçeneği bulunacaktır.

Arama alanının yanında pudra pembesi arka plana
sahip filtreleme butonu yer alacaktır.

### 6.6. Kategori Seçimi

Hayvan türleri arasında geçiş yapılabilmesi için
yatay kaydırılabilir kategori alanı kullanılacaktır.

Başlangıç kategorileri:

- Tümü
- Kedi
- Köpek
- Kuş
- Tavşan
- Diğer

Seçili kategori koyu adaçayı yeşili arka plan
ve beyaz yazı ile gösterilecektir.

### 6.7. Durum Etiketleri

Hayvanların, başvuruların ve görevlerin mevcut
durumları Türkçe ifadelerle gösterilecektir.

Hayvan durumları:

- available → Yuva Arıyor
- under_treatment → Tedavi Altında
- adopted → Sahiplendirildi

Başvuru durumları:

- pending → Beklemede
- approved → Onaylandı
- rejected → Reddedildi

Görev durumları:

- available → Müsait
- assigned → Üstlenildi
- completed → Tamamlandı

Durum etiketlerinde yuvarlatılmış köşeler ve
duruma uygun renkler kullanılacaktır.

## 7. Navigasyon

Uygulamada Material 3 NavigationBar bileşeni
kullanılacaktır.

Standart kullanıcı için alt menüde dört bölüm
bulunacaktır.

- Keşfet
- Favoriler
- Başvurularım
- Profil

Bildirim ekranına üst bölümde yer alan bildirim
ikonu üzerinden erişilecektir.

Gönüllü, veteriner ve barınak yöneticisi rollerinde
kullanıcının yetkilerine uygun navigasyon seçenekleri
sunulacaktır.

Aktif sekmenin diğer sekmelerden kolayca
ayrılabilmesi için adaçayı yeşili tonları
kullanılacaktır.

## 8. Ekran Tasarımları

### 8.1. Başlangıç Ekranı

Başlangıç ekranında kırık beyaz arka plan
kullanılacaktır.

Ekranın merkezinde pati temalı uygulama logosu
ve PatiYuva uygulama adı bulunacaktır.

### 8.2. Giriş ve Kayıt Ekranları

Giriş ve kayıt ekranlarının üst bölümünde uygulama
logosu ve karşılama metni bulunacaktır.

Form alanları ortak tasarım özelliklerine uygun
şekilde oluşturulacaktır.

- Uygulama logosu
- Karşılama başlığı
- Kısa açıklama
- Kullanıcı bilgileri için form alanları
- Ana işlem butonu
- Giriş ve kayıt ekranları arasında geçiş
- Form doğrulama mesajları

### 8.3. Hayvan Keşfet Ekranı

Hayvan keşfet ekranı, kullanıcıların sahiplendirilmeyi
bekleyen hayvanları inceleyebileceği ana ekrandır.

Ekran içeriği yukarıdan aşağıya doğru aşağıdaki
sırayla yerleştirilecektir.

1. PatiYuva logosu ve bildirim ikonu
2. Dostunu bul başlığı
3. Arama alanı ve filtreleme butonu
4. Hayvan türü kategorileri
5. Hayvan kartları
6. Alt navigasyon çubuğu

Telefon ekranlarında yeterli genişlik bulunduğunda
hayvan kartları iki sütun halinde gösterilecektir.

Hayvan kartına dokunulduğunda ilgili hayvanın
detay ekranına geçilecektir.

### 8.4. Hayvan Detay Ekranı

Hayvanın fotoğrafı ekranın üst bölümünde geniş
bir alanda gösterilecektir.

Fotoğrafın altında aşağıdaki bilgiler yer alacaktır.

- Hayvanın adı
- Türü ve ırkı
- Yaşı ve cinsiyeti
- Barınak bilgileri
- Hayvan hakkında açıklama
- Günlük bakım ihtiyaçları
- Kullanıcının yetkisine uygun sağlık ve aşı bilgileri

Kullanıcı bu ekran üzerinden hayvanı favorilerine
ekleyebilecek ve uygun durumlarda sahiplendirme
başvurusu oluşturabilecektir.

### 8.5. Diğer Ekranlar

Uyumluluk, gönüllü görevleri, sağlık kayıtları,
aşı takibi, barınak yönetimi, istatistikler ve
bildirim ekranlarında aynı tasarım kuralları
uygulanacaktır.

Ekranlara ait kullanıcı akışları
docs/05-ekranlar-ve-kullanici-akislari.md
dosyasında açıklanmıştır.

## 9. Yüklenme, Hata ve Boş Durumları

### 9.1. Yüklenme Durumu

Veriler yüklenirken kullanıcıya işlem göstergesi
sunulacaktır. İşlem tamamlanana kadar aynı isteğin
tekrar gönderilmesi engellenecektir.

### 9.2. Hata Durumu

Kullanıcının karşılaştığı hatalar anlaşılır ve
Türkçe mesajlarla bildirilecektir.

Gerekli durumlarda tekrar deneme butonu
gösterilecektir. Teknik hata mesajları doğrudan
kullanıcıya gösterilmeyecektir.

### 9.3. Boş Durum

Liste içerisinde gösterilecek veri bulunmadığında
kullanıcıya açıklayıcı bir mesaj ve ilgili ikon
gösterilecektir.

Gerekli durumlarda kullanıcıyı ilgili işleme
yönlendiren bir buton bulunacaktır.

## 10. Erişilebilirlik ve Kullanılabilirlik

- Metinlerin arka planla yeterli kontrasta
  sahip olmasına dikkat edilecektir.
- Butonlar ve ikonlar kolay dokunulabilir olacaktır.
- İkon butonlarında açıklayıcı etiketler kullanılacaktır.
- Durum bilgileri yalnızca renklerle ifade edilmeyecektir.
- Cihazın yazı boyutu ayarları desteklenecektir.
- Küçük ekranlarda içerik taşmaları önlenecektir.
- Klavye açıldığında form alanları erişilebilir olacaktır.
- Görseller için gerekli durumlarda açıklayıcı
  metinler kullanılacaktır.

## 11. Teknik Kurallar

- Material 3 kullanılacaktır.
- Renkler AppColors sınıfında tanımlanacaktır.
- Tema ayarları AppTheme sınıfında tanımlanacaktır.
- Ortak bileşenler lib/widgets/ klasöründe
  oluşturulacaktır.
- Tekrarlanan arayüz kodları ortak widgetlara
  ayrılacaktır.
- İlk sürümde açık tema kullanılacaktır.
- Karanlık tema bu aşamada geliştirilmeyecektir.
- Gereksiz harici paket eklenmeyecektir.