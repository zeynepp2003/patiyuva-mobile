# Sağlık ve Aşı Yönetimi Modülü

## 1. Amaç

Barınaklarda bulunan hayvanların sağlık durumlarının,
muayene geçmişlerinin, tedavi süreçlerinin ve aşı
bilgilerinin veterinerler tarafından takip edilmesini
sağlamak.

## 2. İlgili Gereksinimler

FR-36, FR-37, FR-38, FR-39, FR-40, FR-41

## 3. İlgili Ekranlar

- S-14 Veteriner Ana Sayfası
- S-15 Sağlık Kayıtları
- S-16 Aşı Yönetimi

## 4. Kullanılacak Tablolar

- animals
- health_records
- vaccines
- vaccination_records
- profiles
- shelter_members

## 5. Sağlık Kayıtlarının Görüntülenmesi

Veteriner, görevli olduğu barınaklarda bulunan
hayvanları listeleyebilir ve hayvan adına göre
arama yapabilir.

Seçilen hayvanın geçmiş muayene ve tedavi kayıtları
en yeniden en eskiye doğru sıralanır.

## 6. Muayene ve Tedavi Kaydı Oluşturma

Veteriner ilgili hayvanı seçerek aşağıdaki bilgileri
içeren bir sağlık kaydı oluşturabilir.

- Muayene tarihi
- Teşhis
- Tedavi bilgileri
- Veteriner notları

Kaydı oluşturan veterinerin kimliği oturum
bilgilerinden alınır.

Kaydedilen bilgiler health_records tablosunda
ilgili hayvanla ilişkilendirilir.

Veteriner gerekli durumlarda mevcut sağlık
kayıtlarını güncelleyebilir.

## 7. Aşı Yönetimi

Veteriner hayvanın daha önce uygulanan aşılarını
görüntüleyebilir ve yeni aşı kaydı oluşturabilir.

Aşı kaydında aşağıdaki bilgiler bulunur.

- Aşı adı
- Uygulama tarihi
- Sonraki aşı tarihi
- Açıklama ve notlar

Aşı çeşitleri vaccines tablosundan alınır.
Uygulanan aşılar vaccination_records tablosunda
saklanır.

## 8. Yaklaşan Aşıların Takibi

Veteriner ana sayfasında bugünden itibaren
önümüzdeki 7 gün içerisinde aşı tarihi bulunan
hayvanlar listelenir.

Her kayıtta hayvan adı, aşı adı ve sonraki aşı
tarihi gösterilir.

Sonraki aşı tarihi bulunmayan kayıtlar bu listeye
dahil edilmez.

## 9. İş Kuralları

- Sağlık ve aşı kayıtlarını yalnızca yetkili
  veterinerler oluşturabilir ve güncelleyebilir.
- Veteriner yalnızca görevli olduğu barınaklara
  ait hayvanların sağlık kayıtlarını yönetebilir.
- Muayene tarihi ve teşhis bilgisi zorunludur.
- Muayene tarihi gelecekte olamaz.
- Aşı adı ve uygulama tarihi zorunludur.
- Aşı uygulama tarihi gelecekte olamaz.
- Sonraki aşı tarihi isteğe bağlıdır.
- Sonraki aşı tarihi uygulama tarihinden
  önce olamaz.
- Her sağlık ve aşı kaydı bir hayvana ve
  bir veterinere bağlı olmalıdır.
- Geçmiş sağlık kayıtlarının korunması amacıyla
  silme işlemi yapılmayacaktır.

## 10. Hata Durumları

- Eksik muayene bilgileri
- Geçersiz muayene tarihi
- Geçersiz aşı tarihi
- Hayvan kaydının bulunamaması
- Yetkisiz işlem girişimi
- Veritabanı bağlantı hatası

## 11. İlgili Test Senaryoları

TC-27, TC-28, TC-29, TC-31 ve TC-34

## 12. Kabul Kriterleri

- Veteriner sağlık kaydı oluşturabilmelidir.
- Oluşturulan kayıt sağlık geçmişinde görünmelidir.
- Mevcut sağlık kayıtları güncellenebilmelidir.
- Aşı geçmişi doğru şekilde listelenmelidir.
- Geçersiz tarihlerle kayıt oluşturulamamalıdır.
- Yaklaşan aşılar ana sayfada gösterilmelidir.
- Yetkisiz kullanıcıların sağlık kayıtlarına
  erişimi engellenmelidir.