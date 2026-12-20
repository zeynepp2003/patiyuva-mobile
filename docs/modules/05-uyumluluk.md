# Hayvan ve Kullanıcı Uyumluluk Modülü

## 1. Amaç

Hayvanların bakım ihtiyaçları ile kullanıcıların yaşam
koşullarını karşılaştırarak sahiplenme sürecinde
kullanıcılara yardımcı olmak.

## 2. İlgili Gereksinimler

FR-24, FR-25, FR-26, FR-27, FR-28

## 3. İlgili Ekranlar

- S-03 Ana Sayfa
- S-05 Hayvan Detay
- S-09 Uyumluluk Testi
- S-10 Uyumluluk Sonucu

## 4. Kullanılacak Tablolar

- compatibility_profiles
- animal_needs
- animals
- profiles

## 5. Uyumluluk Testi

Kullanıcıdan aşağıdaki soruları cevaplaması istenir.

1. Apartman dairesinde mi, müstakil evde mi yaşıyorsunuz?
2. Evinizde bahçe bulunuyor mu?
3. Evde çocuk bulunuyor mu?
4. Başka bir evcil hayvanınız var mı?
5. Günlük bakım için kaç dakika ayırabilirsiniz?
6. Daha önce evcil hayvan beslediniz mi?

Kullanıcının cevapları compatibility_profiles
tablosunda saklanır.

Hayvanın bakım ihtiyaçları ise barınak yöneticisi
tarafından animal_needs tablosuna kaydedilir.

## 6. Uyumluluk Hesaplama Yöntemi

Uyumluluk puanı kural tabanlı ağırlıklı puanlama
yöntemi kullanılarak hesaplanacaktır.

Her kriter için belirlenen koşul sağlandığında
ilgili puan toplam puana eklenecektir.

Koşul sağlanmadığında ilgili kriterden puan
alınmayacaktır.

### 6.1. Yaşam Alanı Uygunluğu (20 Puan)

Kullanıcı müstakil evde yaşıyorsa veya hayvan
apartman yaşamına uygunsa 20 puan verilir.

### 6.2. Bahçe Durumu (15 Puan)

Hayvanın bahçe ihtiyacı yoksa veya kullanıcının
bahçesi varsa 15 puan verilir.

### 6.3. Çocuklarla Uyumluluk (15 Puan)

Kullanıcının evinde çocuk bulunmuyorsa veya hayvan
çocuklarla uyumluysa 15 puan verilir.

### 6.4. Diğer Hayvanlarla Uyumluluk (15 Puan)

Kullanıcının başka evcil hayvanı bulunmuyorsa veya
seçilen hayvan diğer hayvanlarla uyumluysa
15 puan verilir.

### 6.5. Günlük Bakım Süresi (25 Puan)

Kullanıcının günlük ayırabileceği süre, hayvanın
ihtiyaç duyduğu minimum bakım süresine eşit veya
daha fazlaysa 25 puan verilir.

### 6.6. Hayvan Bakım Deneyimi (10 Puan)

Hayvanın deneyimli bir sahibe ihtiyacı yoksa veya
kullanıcının daha önce hayvan bakım deneyimi
bulunuyorsa 10 puan verilir.

## 7. Uyumluluk Sonucunun Değerlendirilmesi

Toplam uyumluluk puanı 0 ile 100 arasında olacaktır.

- 80–100 puan: Yüksek uyumluluk
- 60–79 puan: Orta uyumluluk
- 0–59 puan: Düşük uyumluluk

Sonuç ekranında yüzdelik puan, uyumlu kriterler
ve karşılanmayan bakım ihtiyaçları gösterilecektir.

Çocuklarla veya diğer hayvanlarla uyumsuzluk gibi
önemli durumlar toplam puandan bağımsız olarak
ayrıca belirtilecektir.

## 8. İş Kuralları

- Tüm sorular cevaplanmadan hesaplama yapılamaz.
- Günlük bakım süresi negatif olamaz ve 1440
  dakikayı aşamaz.
- Her kullanıcıya ait tek bir uyumluluk profili bulunur.
- Kullanıcı cevaplarını güncelleyebilir.
- Aynı girdiler aynı uyumluluk sonucunu üretmelidir.
- Eksik hayvan bakım bilgileriyle hesaplama yapılamaz.
- Uyumluluk puanı yalnızca öneri niteliğindedir.
- Düşük puan başvuru yapılmasını engellemez.
- Nihai karar barınak yöneticisine aittir.

## 9. Hata Durumları

- Eksik kullanıcı cevapları
- Geçersiz bakım süresi
- Hayvan ihtiyaç bilgilerinin bulunamaması
- Veritabanı bağlantı hatası

## 10. İlgili Test Senaryoları

TC-20, TC-21, TC-22 ve TC-23

## 11. Kabul Kriterleri

- Tüm kriterler sağlandığında sonuç 100 olmalıdır.
- Hiçbir kriter sağlanmadığında sonuç 0 olmalıdır.
- Karşılanmayan kriterler kullanıcıya gösterilmelidir.
- Kullanıcı testi tekrar gerçekleştirebilmelidir.
- Hesaplama işlemi CompatibilityService sınıfında
  arayüzden bağımsız olarak gerçekleştirilmelidir.