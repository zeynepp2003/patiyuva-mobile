// P-6.2 - Hayvan form doğrulama birim testleri

import 'package:flutter_test/flutter_test.dart';
import 'package:patiyuva_mobile/models/animal_type.dart';
import 'package:patiyuva_mobile/models/breed.dart';
import 'package:patiyuva_mobile/utils/animal_validators.dart';

void main() {
  final today = DateTime(2026, 12, 25);

  final animalTypes = [
    AnimalType(id: 1, name: 'Kedi'),
    AnimalType(id: 2, name: 'Köpek'),
  ];

  final breeds = [
    Breed(id: 1, animalTypeId: 1, name: 'Tekir'),
    Breed(id: 2, animalTypeId: 2, name: 'Golden Retriever'),
  ];

  group('Hayvan adı doğrulaması', () {
    test('Geçerli hayvan adı kabul edilir', () {
      expect(AnimalValidators.validateName('Pamuk'), isNull);
    });

    test('Türkçe karakter içeren isim kabul edilir', () {
      expect(AnimalValidators.validateName('Tarçın'), isNull);
    });

    test('Null isim reddedilir', () {
      expect(
        AnimalValidators.validateName(null),
        'Hayvan adı boş bırakılamaz.',
      );
    });

    test('Boş isim reddedilir', () {
      expect(AnimalValidators.validateName(''), isNotNull);
    });

    test('Yalnızca boşluk içeren isim reddedilir', () {
      expect(AnimalValidators.validateName('   '), isNotNull);
    });
  });

  group('Hayvan türü doğrulaması', () {
    test('Geçerli hayvan türü kabul edilir', () {
      expect(AnimalValidators.validateAnimalType(1, animalTypes), isNull);
    });

    test('Seçilmemiş hayvan türü reddedilir', () {
      expect(
        AnimalValidators.validateAnimalType(null, animalTypes),
        'Lütfen hayvan türünü seçiniz.',
      );
    });

    test('Listede bulunmayan tür reddedilir', () {
      expect(
        AnimalValidators.validateAnimalType(99, animalTypes),
        'Geçerli bir hayvan türü seçiniz.',
      );
    });

    test('Boş tür listesinde seçim reddedilir', () {
      expect(AnimalValidators.validateAnimalType(1, []), isNotNull);
    });
  });

  group('Hayvan ırkı doğrulaması', () {
    test('Geçerli tür ve ırk eşleşmesi kabul edilir', () {
      expect(AnimalValidators.validateBreed(1, 1, breeds), isNull);
    });

    test('Irk seçilmemesi kabul edilir', () {
      expect(AnimalValidators.validateBreed(null, 1, breeds), isNull);
    });

    test('Kedi için köpek ırkı seçilemez', () {
      expect(
        AnimalValidators.validateBreed(2, 1, breeds),
        'Seçilen ırk hayvan türüne uygun değildir.',
      );
    });

    test('Köpek için kedi ırkı seçilemez', () {
      expect(AnimalValidators.validateBreed(1, 2, breeds), isNotNull);
    });

    test('Tür seçilmeden ırk seçilemez', () {
      expect(
        AnimalValidators.validateBreed(1, null, breeds),
        'Öncelikle hayvan türünü seçiniz.',
      );
    });

    test('Mevcut olmayan ırk reddedilir', () {
      expect(AnimalValidators.validateBreed(99, 1, breeds), isNotNull);
    });
  });

  group('Doğum tarihi doğrulaması', () {
    test('Geçmiş tarih kabul edilir', () {
      expect(
        AnimalValidators.validateBirthDate(
          DateTime(2024, 5, 10),
          referenceDate: today,
        ),
        isNull,
      );
    });

    test('Bugünün tarihi kabul edilir', () {
      expect(
        AnimalValidators.validateBirthDate(today, referenceDate: today),
        isNull,
      );
    });

    test('Bilinmeyen doğum tarihi kabul edilir', () {
      expect(
        AnimalValidators.validateBirthDate(null, referenceDate: today),
        isNull,
      );
    });

    test('Gelecekteki doğum tarihi reddedilir', () {
      expect(
        AnimalValidators.validateBirthDate(
          DateTime(2026, 12, 26),
          referenceDate: today,
        ),
        'Doğum tarihi gelecekte olamaz.',
      );
    });

    test('Saat bilgisi doğrulamayı etkilemez', () {
      expect(
        AnimalValidators.validateBirthDate(
          DateTime(2026, 12, 25, 23, 59),
          referenceDate: today,
        ),
        isNull,
      );
    });
  });

  group('Cinsiyet doğrulaması', () {
    test('Dişi seçimi kabul edilir', () {
      expect(AnimalValidators.validateGender('female'), isNull);
    });

    test('Erkek seçimi kabul edilir', () {
      expect(AnimalValidators.validateGender('male'), isNull);
    });

    test('Seçilmemiş cinsiyet reddedilir', () {
      expect(AnimalValidators.validateGender(null), 'Lütfen cinsiyet seçiniz.');
    });

    test('Geçersiz cinsiyet reddedilir', () {
      expect(
        AnimalValidators.validateGender('invalid'),
        'Geçerli bir cinsiyet seçiniz.',
      );
    });
  });

  group('Hayvan durumu doğrulaması', () {
    test('Sahiplendirilmeye uygun durumu kabul edilir', () {
      expect(AnimalValidators.validateStatus('available'), isNull);
    });

    test('Tedavi altında durumu kabul edilir', () {
      expect(AnimalValidators.validateStatus('under_treatment'), isNull);
    });

    test('Sahiplendirildi durumu kabul edilir', () {
      expect(AnimalValidators.validateStatus('adopted'), isNull);
    });

    test('Geçersiz durum reddedilir', () {
      expect(
        AnimalValidators.validateStatus('invalid'),
        'Geçerli bir hayvan durumu seçiniz.',
      );
    });

    test('Null durum reddedilir', () {
      expect(AnimalValidators.validateStatus(null), isNotNull);
    });
  });

  group('Barınak doğrulaması', () {
    test('Geçerli barınak kimliği kabul edilir', () {
      expect(
        AnimalValidators.validateShelter(
          '123e4567-e89b-12d3-a456-426614174000',
        ),
        isNull,
      );
    });

    test('Null barınak kimliği reddedilir', () {
      expect(
        AnimalValidators.validateShelter(null),
        'Barınak bilgisi bulunamadı.',
      );
    });

    test('Boş barınak kimliği reddedilir', () {
      expect(AnimalValidators.validateShelter('   '), isNotNull);
    });
  });

  group('Yaş aralığı doğrulaması', () {
    test('Geçerli yaş aralığı kabul edilir', () {
      expect(AnimalValidators.validateAgeRange(1, 5), isNull);
    });

    test('İki alan da boş bırakılabilir', () {
      expect(AnimalValidators.validateAgeRange(null, null), isNull);
    });

    test('Yalnızca minimum yaş girilebilir', () {
      expect(AnimalValidators.validateAgeRange(2, null), isNull);
    });

    test('Yalnızca maksimum yaş girilebilir', () {
      expect(AnimalValidators.validateAgeRange(null, 5), isNull);
    });

    test('Sıfır yaş kabul edilir', () {
      expect(AnimalValidators.validateAgeRange(0, 0), isNull);
    });

    test('Eşit yaş değerleri kabul edilir', () {
      expect(AnimalValidators.validateAgeRange(3, 3), isNull);
    });

    test('Negatif minimum yaş reddedilir', () {
      expect(
        AnimalValidators.validateAgeRange(-1, 5),
        'Yaş değeri negatif olamaz.',
      );
    });

    test('Negatif maksimum yaş reddedilir', () {
      expect(
        AnimalValidators.validateAgeRange(0, -2),
        'Yaş değeri negatif olamaz.',
      );
    });

    test('Minimum yaş maksimum yaştan büyük olamaz', () {
      expect(
        AnimalValidators.validateAgeRange(8, 3),
        'Minimum yaş maksimum yaştan büyük olamaz.',
      );
    });
  });

  group('Günlük bakım süresi doğrulaması', () {
    test('Geçerli bakım süresi kabul edilir', () {
      expect(AnimalValidators.validateDailyMinutes('30'), isNull);
    });

    test('Alt sınır olan sıfır kabul edilir', () {
      expect(AnimalValidators.validateDailyMinutes('0'), isNull);
    });

    test('Üst sınır olan 1440 kabul edilir', () {
      expect(AnimalValidators.validateDailyMinutes('1440'), isNull);
    });

    test('Negatif bakım süresi reddedilir', () {
      expect(AnimalValidators.validateDailyMinutes('-1'), isNotNull);
    });

    test('1440 üzerindeki değer reddedilir', () {
      expect(
        AnimalValidators.validateDailyMinutes('1441'),
        'Bakım süresi 0 ile 1440 dakika arasında olmalıdır.',
      );
    });

    test('Ondalıklı değer reddedilir', () {
      expect(AnimalValidators.validateDailyMinutes('15.5'), isNotNull);
    });

    test('Harf içeren değer reddedilir', () {
      expect(AnimalValidators.validateDailyMinutes('abc'), isNotNull);
    });

    test('Boş bakım süresi reddedilir', () {
      expect(
        AnimalValidators.validateDailyMinutes(''),
        'Günlük bakım süresi boş bırakılamaz.',
      );
    });

    test('Null bakım süresi reddedilir', () {
      expect(AnimalValidators.validateDailyMinutes(null), isNotNull);
    });
  });
}
