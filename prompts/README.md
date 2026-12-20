# PatiYuva – Prompt Driven Development

Bu klasör, PatiYuva uygulamasının geliştirilmesi sırasında
yapay zekâya verilen promptları ve bu promptlara ait
kabul kriterlerini içermektedir.

## 1. Geliştirme Yöntemi

Proje Prompt Driven Development (PDD) yaklaşımıyla
geliştirilecektir.

Her özellik için öncelikle ilgili gereksinimler ve
iş kuralları incelenecek, ardından bu gereksinimlere
uygun promptlar hazırlanacaktır.

Geliştirme sürecinde aşağıdaki sıra izlenecektir.

1. İlgili gereksinimlerin belirlenmesi
2. Modül dokümanının incelenmesi
3. Promptların hazırlanması
4. Kabul kriterlerinin belirlenmesi
5. Kodun üretilmesi
6. Kodun incelenmesi ve test edilmesi
7. Gerekli düzeltmelerin yapılması

## 2. Prompt Numaralandırma

Her prompt kendine ait benzersiz bir numara ile
tanımlanacaktır.

- P-1.1 – Proje kurulumu
- P-1.2 – Klasör yapısının oluşturulması
- P-2.1 – Veri modellerinin oluşturulması

Kabul kriterleri AC, fonksiyonel gereksinimler FR
ve test senaryoları TC ile ifade edilecektir.

Üretilen kaynak kodların başında ilgili prompt
numarasına yorum satırı olarak yer verilecektir.

Örnek:

```dart
// P-1.1 - Proje kurulumu
```

## 3. Prompt Şablonu

Her prompt dokümanında aşağıdaki bölümler bulunacaktır.

- Amaç
- Bağlam
- İlgili gereksinimler
- Promptlar
- Kabul kriterleri
- Beklenen çıktılar
- İlgili testler

## 4. Genel Yapay Zekâ Talimatları

Aşağıdaki kurallar bütün geliştirme promptlarında
ortak bağlam olarak kullanılacaktır.

```text
Deneyimli bir Flutter ve Dart geliştiricisi olarak
PatiYuva mobil uygulamasını geliştir.

Proje dokümanlarında tanımlanan gereksinimlere,
veritabanı tasarımına ve iş kurallarına uygun hareket et.

Teknik kurallar:

- Flutter ve Dart kullan.
- Material 3 tasarım yaklaşımını uygula.
- Arayüz metinlerini Türkçe yaz.
- Sınıf, metot ve değişken isimlerini İngilizce yaz.
- Dosya isimlerinde snake_case kullan.
- Backend işlemlerinde Supabase kullan.
- Veritabanı olarak PostgreSQL kullan.
- Kimlik doğrulama işlemlerinde Supabase Auth kullan.
- Durum yönetiminde ChangeNotifier kullan.
- Veri erişiminde Repository Pattern uygula.
- İş kurallarını arayüz kodlarından ayrı tut.
- Ekranlarda doğrudan veritabanı sorgusu çalıştırma.
- Ortak arayüz bileşenlerini widgets klasöründe tanımla.
- Tekrarlanan kodlardan kaçın.
- Gereksiz paket ve bağımlılık ekleme.
- Asenkron işlemlerde hata yönetimi uygula.
- Loading, error ve empty state durumlarını ele al.
- Form alanlarında gerekli doğrulamaları gerçekleştir.
- Yetkilendirme işlemlerini backend seviyesinde uygula.
- Gizli anahtarları kaynak koduna ekleme.
- Her iş kuralı için uygun testler oluştur.
- Kodları sade, okunabilir ve açıklanabilir şekilde yaz.
- İlgili prompt numarasını dosya başına yorum olarak ekle.
- İstenen özelliklerin dışında yeni özellik ekleme.
- Mevcut çalışan özellikleri bozma.
- Değiştirilen ve oluşturulan dosyaları belirt.
- flutter analyze ve flutter test sonuçlarını kontrol et.
- Çalıştırılmayan testleri başarılı olarak bildirme.
```

## 5. Referans Dokümanlar

Geliştirme sırasında aşağıdaki dokümanlar
referans alınacaktır.

- docs/01-proje-tanimi.md
- docs/02-fonksiyonel-gereksinimler.md
- docs/03-teknik-mimari.md
- docs/04-veritabani-tasarimi.md
- docs/05-ekranlar-ve-kullanici-akislari.md
- docs/07-kimlik-dogrulama-ve-yetkilendirme.md
- docs/08-test-plani.md
- docs/modules/

## 6. Prompt Grupları

01. Proje kurulumu ve mimari
02. Veri modelleri
03. Supabase ve veritabanı kurulumu
04. Ortak arayüz bileşenleri ve tema
05. Kimlik doğrulama ve profil
06. Hayvan yönetimi
07. Favoriler
08. Sahiplendirme işlemleri
09. Uyumluluk algoritması
10. Gönüllü görevleri
11. Sağlık ve aşı yönetimi
12. Barınak yönetimi ve istatistikler
13. Bildirimler
14. Test ve kalite kontrolü

## 7. İzlenebilirlik

Her prompt ilgili gereksinimler, kaynak kod dosyaları,
kabul kriterleri ve test senaryoları ile
ilişkilendirilecektir.

Geliştirme sırasında yapılan düzeltmeler ilgili
prompt dokümanına eklenecektir.

Gereksinim değişikliği olduğunda öncelikle ilgili
dokümantasyon ve prompt güncellenecek, ardından
kaynak kod üzerinde değişiklik yapılacaktır.