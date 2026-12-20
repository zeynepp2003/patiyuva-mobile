# Barınak Yönetimi ve İstatistikler Modülü

## 1. Amaç

Barınak yöneticilerinin sorumlu oldukları barınağın
bilgilerini yönetmelerini ve barınaktaki faaliyetleri
istatistikler üzerinden takip etmelerini sağlamak.

## 2. İlgili Gereksinimler

FR-42, FR-43, FR-44, FR-45, FR-46

## 3. İlgili Ekranlar

- S-17 Yönetici Paneli
- S-18 Hayvan Yönetimi
- S-19 Başvuru Yönetimi
- S-20 Görev Yönetimi

## 4. Kullanılacak Tablolar

- shelters
- shelter_members
- animals
- adoption_applications
- adoptions
- tasks
- profiles

## 5. Barınak Bilgilerinin Yönetimi

Barınak yöneticisi sorumlu olduğu barınağın
bilgilerini görüntüleyebilir ve güncelleyebilir.

Düzenlenebilecek bilgiler:

- Barınak adı
- Şehir
- Adres
- Telefon numarası
- Barınak kapasitesi

Değişiklikler doğrulandıktan sonra shelters
tablosuna kaydedilir.

## 6. Yönetici Paneli

Yönetici panelinde barınağın güncel durumunu
gösteren özet bilgi kartları bulunacaktır.

- Barınakta bulunan hayvan sayısı
- Sahiplendirilen hayvan sayısı
- Bekleyen başvuru sayısı
- Üstlenilmeyi bekleyen görev sayısı
- Tedavi altındaki hayvan sayısı
- Barınak doluluk oranı

İstatistikler yalnızca yöneticinin sorumlu
olduğu barınağa ait verilerden hesaplanacaktır.

## 7. İstatistiklerin Hesaplanması

### 7.1. Barınaktaki Hayvan Sayısı

Durumu available veya under_treatment olan
hayvanların toplam sayısı hesaplanır.

### 7.2. Sahiplendirilen Hayvan Sayısı

Durumu adopted olan hayvanların toplam
sayısı hesaplanır.

### 7.3. Bekleyen Başvuru Sayısı

Durumu pending olan sahiplendirme
başvurularının sayısı hesaplanır.

### 7.4. Bekleyen Görev Sayısı

Durumu available olan görevlerin sayısı
hesaplanır.

### 7.5. Tedavi Altındaki Hayvan Sayısı

Durumu under_treatment olan hayvanların
sayısı hesaplanır.

### 7.6. Barınak Doluluk Oranı

Barınakta bulunan hayvan sayısının toplam
kapasiteye bölünmesiyle hesaplanır.

Doluluk oranı = (Mevcut hayvan sayısı / Kapasite) × 100

Sahiplendirilmiş hayvanlar doluluk oranına
dahil edilmez.

## 8. Grafikler

Yönetici panelinde hayvanların durumlarına göre
dağılımını gösteren bir daire grafiği bulunacaktır.

Grafikte aşağıdaki kategoriler yer alacaktır.

- Sahiplendirilmeye uygun hayvanlar
- Tedavi altındaki hayvanlar
- Sahiplendirilen hayvanlar

Barınak doluluk oranı ise yatay ilerleme
çubuğu ve yüzdelik değer ile gösterilecektir.

## 9. İş Kuralları

- Yönetici yalnızca sorumlu olduğu barınağın
  bilgilerini değiştirebilir.
- Barınak adı, şehir, adres ve kapasite
  bilgileri zorunludur.
- Kapasite sıfırdan büyük bir tam sayı olmalıdır.
- Kapasite mevcut hayvan sayısının altına
  düşürülemez.
- Kapasitesi dolmuş barınağa yeni hayvan
  kaydı eklenemez.
- İstatistikler güncel veritabanı kayıtlarından
  hesaplanmalıdır.
- Panel yeniden açıldığında veya yenilendiğinde
  istatistikler güncellenmelidir.
- Veri bulunmadığında ilgili sayaçlar sıfır
  olarak gösterilmelidir.

## 10. Hata Durumları

- Eksik barınak bilgileri
- Geçersiz kapasite değeri
- Barınak kapasitesinin dolması
- Barınak kaydının bulunamaması
- İstatistiklerin yüklenememesi
- Yetkisiz işlem girişimi

## 11. İlgili Test Senaryoları

TC-38, TC-39 ve TC-40

## 12. Kabul Kriterleri

- Barınak bilgileri güncellenebilmelidir.
- Hayvan sayıları doğru hesaplanmalıdır.
- Bekleyen başvuru ve görev sayıları doğru
  görüntülenmelidir.
- Doluluk oranı doğru hesaplanmalıdır.
- Grafikler güncel verileri yansıtmalıdır.
- Kapasite sınırını aşan kayıtlar engellenmelidir.
- Yönetici başka barınakların bilgilerini
  değiştirememelidir.