# PatiYuva – Fonksiyonel Gereksinimler

Bu dokümanda uygulamanın kullanıcı rollerine göre
gerçekleştirmesi gereken işlemler ve temel iş kuralları
tanımlanmıştır.

## 1. Kimlik Doğrulama ve Kullanıcı Yönetimi

- FR-01: Kullanıcı e-posta ve şifre ile kayıt olabilmelidir.
- FR-02: Kayıtlı kullanıcı sisteme giriş yapabilmelidir.
- FR-03: Kullanıcı hesabından çıkış yapabilmelidir.
- FR-04: Kullanıcı profil bilgilerini görüntüleyebilmeli
  ve güncelleyebilmelidir.
- FR-05: Kullanıcı giriş yaptıktan sonra rolüne uygun
  ana sayfaya yönlendirilmelidir.
- FR-06: Kullanıcı yalnızca yetkili olduğu işlemleri
  gerçekleştirebilmelidir.

## 2. Hayvan Yönetimi

- FR-07: Barınak yöneticisi hayvan kaydı oluşturabilmelidir.
- FR-08: Barınak yöneticisi hayvan bilgilerini
  güncelleyebilmelidir.
- FR-09: Barınak yöneticisi hayvan kaydını silebilmelidir.
- FR-10: Kullanıcı sahiplendirilmeye uygun hayvanları
  listeleyebilmelidir.
- FR-11: Kullanıcı hayvanları isim, tür, yaş ve cinsiyete
  göre arayabilmeli ve filtreleyebilmelidir.
- FR-12: Kullanıcı hayvanın fotoğrafını, yaşını, türünü,
  cinsiyetini, açıklamasını ve barınak bilgilerini
  görüntüleyebilmelidir.

## 3. Favoriler

- FR-13: Kullanıcı hayvanları favorilerine ekleyebilmelidir.
- FR-14: Kullanıcı favorilerinden hayvan çıkarabilmelidir.
- FR-15: Kullanıcı favori hayvanlarını listeleyebilmelidir.
- FR-16: Aynı hayvan bir kullanıcının favorilerine
  birden fazla kez eklenememelidir.

## 4. Sahiplendirme Başvuruları

- FR-17: Kullanıcı sahiplendirme başvurusu oluşturabilmelidir.
- FR-18: Kullanıcı kendi başvurularını ve başvuru
  durumlarını görüntüleyebilmelidir.
- FR-19: Barınak yöneticisi kendi barınağına ait
  başvuruları inceleyebilmelidir.
- FR-20: Barınak yöneticisi başvuruyu onaylayabilmeli
  veya reddedebilmelidir.
- FR-21: Aynı kullanıcı aynı hayvan için birden fazla
  bekleyen başvuru oluşturamamalıdır.
- FR-22: Başvurusu onaylanan hayvanın durumu
  sahiplendirildi olarak güncellenmelidir.
- FR-23: Sahiplendirilen hayvan için yeni başvuru
  alınmamalıdır.

## 5. Hayvan ve Kullanıcı Uyumluluğu

- FR-24: Kullanıcı yaşam koşullarına ilişkin soruları
  cevaplayabilmelidir.
- FR-25: Sistem, kullanıcı cevapları ile hayvanın
  bakım ihtiyaçlarını karşılaştırmalıdır.
- FR-26: Uyumluluk puanı 0 ile 100 arasında
  hesaplanmalıdır.
- FR-27: Kullanıcı uyumluluk sonucunu görüntüleyebilmelidir.
- FR-28: Uyumluluk sonucu yalnızca öneri amacıyla
  kullanılmalı ve başvuru yapılmasını engellememelidir.

## 6. Gönüllü ve Görev Yönetimi

- FR-29: Barınak yöneticisi bakım görevi oluşturabilmelidir.
- FR-30: Barınak yöneticisi görevleri düzenleyebilmeli
  ve silebilmelidir.
- FR-31: Gönüllü, uygun görevleri listeleyebilmelidir.
- FR-32: Gönüllü, uygun bir görevi üstlenebilmelidir.
- FR-33: Gönüllü, üstlendiği görevi tamamlandı olarak
  işaretleyebilmelidir.
- FR-34: Gönüllü görev geçmişini görüntüleyebilmelidir.
- FR-35: Bir görev aynı anda birden fazla gönüllü
  tarafından üstlenilememelidir.

## 7. Sağlık ve Aşı Yönetimi

- FR-36: Veteriner hayvanların sağlık geçmişini
  görüntüleyebilmelidir.
- FR-37: Veteriner muayene ve tedavi kaydı
  oluşturabilmelidir.
- FR-38: Veteriner sağlık kayıtlarını güncelleyebilmelidir.
- FR-39: Veteriner aşı kaydı oluşturabilmelidir.
- FR-40: Veteriner aşı tarihlerini ve bilgilerini
  güncelleyebilmelidir.
- FR-41: Veteriner yaklaşan aşıları görüntüleyebilmelidir.

## 8. Barınak Yönetimi ve İstatistikler

- FR-42: Barınak yöneticisi kendi barınağının bilgilerini
  görüntüleyebilmeli ve güncelleyebilmelidir.
- FR-43: Barınak yöneticisi barınaktaki hayvan sayısını
  görüntüleyebilmelidir.
- FR-44: Barınak yöneticisi sahiplendirilen hayvan
  sayısını görüntüleyebilmelidir.
- FR-45: Barınak yöneticisi bekleyen başvuru ve görev
  sayılarını görüntüleyebilmelidir.
- FR-46: İstatistikler grafikler ve özet kartları
  üzerinden gösterilmelidir.

## 9. Bildirimler

- FR-47: Başvuru sonucu kullanıcıya uygulama içi
  bildirim olarak iletilmelidir.
- FR-48: Gönüllü, görevleriyle ilgili bildirimleri
  görüntüleyebilmelidir.
- FR-49: Kullanıcı kendi bildirimlerini listeleyebilmelidir.
- FR-50: Kullanıcı bildirimlerini okundu olarak
  işaretleyebilmelidir.