// P-6.2 - Hayvan yaş hesaplama birim testleri

import 'package:flutter_test/flutter_test.dart';
import 'package:patiyuva_mobile/utils/animal_age_helper.dart';

void main() {
  final today = DateTime(2026, 12, 25);

  group('AnimalAgeHelper - Yıl hesaplama', () {
    test('Doğum tarihi bilinmiyorsa null döndürür', () {
      final result = AnimalAgeHelper.calculateAgeInYears(
        null,
        referenceDate: today,
      );

      expect(result, isNull);
    });

    test('Gelecekteki doğum tarihi reddedilir', () {
      final result = AnimalAgeHelper.calculateAgeInYears(
        DateTime(2027, 1, 1),
        referenceDate: today,
      );

      expect(result, isNull);
    });

    test('Bugün doğan hayvan sıfır yaşındadır', () {
      final result = AnimalAgeHelper.calculateAgeInYears(
        today,
        referenceDate: today,
      );

      expect(result, 0);
    });

    test('Tam bir yaşındaki hayvan doğru hesaplanır', () {
      final result = AnimalAgeHelper.calculateAgeInYears(
        DateTime(2025, 12, 25),
        referenceDate: today,
      );

      expect(result, 1);
    });

    test('Doğum günü henüz gelmemiş hayvan', () {
      final result = AnimalAgeHelper.calculateAgeInYears(
        DateTime(2023, 12, 26),
        referenceDate: today,
      );

      expect(result, 2);
    });

    test('Doğum günü geçmiş hayvan', () {
      final result = AnimalAgeHelper.calculateAgeInYears(
        DateTime(2023, 5, 10),
        referenceDate: today,
      );

      expect(result, 3);
    });

    test('Artık yılda doğan hayvanın yaşı hesaplanır', () {
      final result = AnimalAgeHelper.calculateAgeInYears(
        DateTime(2024, 2, 29),
        referenceDate: DateTime(2025, 2, 28),
      );

      expect(result, 1);
    });

    test('Doğum gününden bir gün önce yaş artmaz', () {
      final result = AnimalAgeHelper.calculateAgeInYears(
        DateTime(2024, 2, 29),
        referenceDate: DateTime(2025, 2, 27),
      );

      expect(result, 0);
    });

    test('Saat bilgisi yaş hesaplamasını etkilemez', () {
      final result = AnimalAgeHelper.calculateAgeInYears(
        DateTime(2025, 12, 25, 23, 59),
        referenceDate: DateTime(2026, 12, 25, 8),
      );

      expect(result, 1);
    });
  });

  group('AnimalAgeHelper - Ay hesaplama', () {
    test('Bilinmeyen tarih null döndürür', () {
      expect(
        AnimalAgeHelper.calculateAgeInMonths(null, referenceDate: today),
        isNull,
      );
    });

    test('Gelecekteki tarih null döndürür', () {
      expect(
        AnimalAgeHelper.calculateAgeInMonths(
          DateTime(2027, 1, 1),
          referenceDate: today,
        ),
        isNull,
      );
    });

    test('Bir aydan küçük hayvan', () {
      final result = AnimalAgeHelper.calculateAgeInMonths(
        DateTime(2026, 12, 10),
        referenceDate: today,
      );

      expect(result, 0);
    });

    test('Tam bir aylık hayvan', () {
      final result = AnimalAgeHelper.calculateAgeInMonths(
        DateTime(2026, 11, 25),
        referenceDate: today,
      );

      expect(result, 1);
    });

    test('Altı aylık hayvan', () {
      final result = AnimalAgeHelper.calculateAgeInMonths(
        DateTime(2026, 6, 25),
        referenceDate: today,
      );

      expect(result, 6);
    });

    test('On bir aylık hayvan', () {
      final result = AnimalAgeHelper.calculateAgeInMonths(
        DateTime(2026, 1, 25),
        referenceDate: today,
      );

      expect(result, 11);
    });

    test('Ayın son gününde doğan hayvan', () {
      final result = AnimalAgeHelper.calculateAgeInMonths(
        DateTime(2025, 1, 31),
        referenceDate: DateTime(2025, 2, 28),
      );

      expect(result, 1);
    });

    test('Artık yılda ay sonu hesaplaması', () {
      final result = AnimalAgeHelper.calculateAgeInMonths(
        DateTime(2024, 1, 31),
        referenceDate: DateTime(2024, 2, 29),
      );

      expect(result, 1);
    });

    test('Tamamlanmayan ay hesaba katılmaz', () {
      final result = AnimalAgeHelper.calculateAgeInMonths(
        DateTime(2026, 6, 26),
        referenceDate: today,
      );

      expect(result, 5);
    });
  });

  group('AnimalAgeHelper - Türkçe yaş gösterimi', () {
    test('Bilinmeyen yaş gösterimi', () {
      expect(
        AnimalAgeHelper.formatAge(null, referenceDate: today),
        'Yaşı bilinmiyor',
      );
    });

    test('Bir aydan küçük gösterimi', () {
      expect(
        AnimalAgeHelper.formatAge(DateTime(2026, 12, 15), referenceDate: today),
        '1 aydan küçük',
      );
    });

    test('Bir aylık gösterimi', () {
      expect(
        AnimalAgeHelper.formatAge(DateTime(2026, 11, 25), referenceDate: today),
        '1 aylık',
      );
    });

    test('Altı aylık gösterimi', () {
      expect(
        AnimalAgeHelper.formatAge(DateTime(2026, 6, 25), referenceDate: today),
        '6 aylık',
      );
    });

    test('On bir aylık gösterimi', () {
      expect(
        AnimalAgeHelper.formatAge(DateTime(2026, 1, 25), referenceDate: today),
        '11 aylık',
      );
    });

    test('Bir yaşında gösterimi', () {
      expect(
        AnimalAgeHelper.formatAge(DateTime(2025, 12, 25), referenceDate: today),
        '1 yaşında',
      );
    });

    test('Üç yaşında gösterimi', () {
      expect(
        AnimalAgeHelper.formatAge(DateTime(2023, 5, 10), referenceDate: today),
        '3 yaşında',
      );
    });

    test('Gelecekteki tarih bilinmeyen yaş gösterir', () {
      expect(
        AnimalAgeHelper.formatAge(DateTime(2027, 1, 1), referenceDate: today),
        'Yaşı bilinmiyor',
      );
    });
  });
}
