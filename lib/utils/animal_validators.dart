// P-6.2 - Hayvan formu doğrulama işlemleri

import '../models/animal_type.dart';
import '../models/breed.dart';

class AnimalValidators {
  AnimalValidators._();

  // Hayvan adı doğrulaması
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Hayvan adı boş bırakılamaz.';
    }

    return null;
  }

  // Hayvan türü doğrulaması
  static String? validateAnimalType(int? value, List<AnimalType> animalTypes) {
    if (value == null) {
      return 'Lütfen hayvan türünü seçiniz.';
    }

    final exists = animalTypes.any((type) => type.id == value);

    if (!exists) {
      return 'Geçerli bir hayvan türü seçiniz.';
    }

    return null;
  }

  // Hayvan türü ve ırk uyumluluğu
  static String? validateBreed(
    int? breedId,
    int? animalTypeId,
    List<Breed> breeds,
  ) {
    if (breedId == null) return null;

    if (animalTypeId == null) {
      return 'Öncelikle hayvan türünü seçiniz.';
    }

    final isValid = breeds.any(
      (breed) => breed.id == breedId && breed.animalTypeId == animalTypeId,
    );

    if (!isValid) {
      return 'Seçilen ırk hayvan türüne uygun değildir.';
    }

    return null;
  }

  // Doğum tarihi doğrulaması
  static String? validateBirthDate(DateTime? value, {DateTime? referenceDate}) {
    if (value == null) return null;

    final now = referenceDate ?? DateTime.now();

    final today = DateTime.utc(now.year, now.month, now.day);

    final birthDate = DateTime.utc(value.year, value.month, value.day);

    if (birthDate.isAfter(today)) {
      return 'Doğum tarihi gelecekte olamaz.';
    }

    return null;
  }

  // Cinsiyet doğrulaması
  static String? validateGender(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Lütfen cinsiyet seçiniz.';
    }

    const validGenders = {'female', 'male'};

    if (!validGenders.contains(value)) {
      return 'Geçerli bir cinsiyet seçiniz.';
    }

    return null;
  }

  // Hayvan durumu doğrulaması
  static String? validateStatus(String? value) {
    const validStatuses = {'available', 'under_treatment', 'adopted'};

    if (!validStatuses.contains(value)) {
      return 'Geçerli bir hayvan durumu seçiniz.';
    }

    return null;
  }

  // Barınak doğrulaması
  static String? validateShelter(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Barınak bilgisi bulunamadı.';
    }

    return null;
  }

  // Yaş aralığı doğrulaması
  static String? validateAgeRange(int? minAge, int? maxAge) {
    if (minAge != null && minAge < 0) {
      return 'Yaş değeri negatif olamaz.';
    }

    if (maxAge != null && maxAge < 0) {
      return 'Yaş değeri negatif olamaz.';
    }

    if (minAge != null && maxAge != null && minAge > maxAge) {
      return 'Minimum yaş maksimum yaştan büyük olamaz.';
    }

    return null;
  }

  // Günlük bakım süresi doğrulaması
  static String? validateDailyMinutes(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Günlük bakım süresi boş bırakılamaz.';
    }

    final minutes = int.tryParse(value.trim(), radix: 10);

    if (minutes == null || minutes < 0 || minutes > 1440) {
      return 'Bakım süresi 0 ile 1440 dakika arasında olmalıdır.';
    }

    return null;
  }
}
