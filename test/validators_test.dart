// P-5.10 - Form doğrulama birim testleri

import 'package:flutter_test/flutter_test.dart';
import 'package:patiyuva_mobile/utils/validators.dart';

void main() {
  group('E-posta doğrulama testleri', () {
    test('Geçerli e-posta kabul edilmeli', () {
      expect(Validators.validateEmail('test@example.com'), isNull);
    });

    test('Geçersiz e-posta reddedilmeli', () {
      expect(
        Validators.validateEmail('testexample.com'),
        'Geçerli bir e-posta adresi giriniz.',
      );
    });

    test('Boş e-posta reddedilmeli', () {
      expect(Validators.validateEmail(''), 'E-posta alanı boş bırakılamaz.');
    });

    test('Null e-posta reddedilmeli', () {
      expect(Validators.validateEmail(null), 'E-posta alanı boş bırakılamaz.');
    });

    test('Alan adı eksik e-posta reddedilmeli', () {
      expect(
        Validators.validateEmail('test@'),
        'Geçerli bir e-posta adresi giriniz.',
      );
    });
  });

  group('Şifre doğrulama testleri', () {
    test('Yedi karakterli şifre reddedilmeli', () {
      expect(
        Validators.validatePassword('1234567'),
        'Şifre en az 8 karakter olmalıdır.',
      );
    });

    test('Sekiz karakterli şifre kabul edilmeli', () {
      expect(Validators.validatePassword('12345678'), isNull);
    });

    test('Sekiz karakterden uzun şifre kabul edilmeli', () {
      expect(Validators.validatePassword('PatiYuva123'), isNull);
    });

    test('Boş şifre reddedilmeli', () {
      expect(Validators.validatePassword(''), 'Şifre alanı boş bırakılamaz.');
    });

    test('Yalnızca boşluk içeren şifre reddedilmeli', () {
      expect(
        Validators.validatePassword('        '),
        'Şifre alanı boş bırakılamaz.',
      );
    });
  });

  group('Şifre tekrarı doğrulama testleri', () {
    test('Eşleşen şifreler kabul edilmeli', () {
      expect(
        Validators.validateConfirmPassword('PatiYuva123', 'PatiYuva123'),
        isNull,
      );
    });

    test('Eşleşmeyen şifreler reddedilmeli', () {
      expect(
        Validators.validateConfirmPassword('PatiYuva123', 'PatiYuva456'),
        'Şifreler eşleşmiyor.',
      );
    });

    test('Boş şifre tekrarı reddedilmeli', () {
      expect(
        Validators.validateConfirmPassword('', 'PatiYuva123'),
        'Şifre alanı boş bırakılamaz.',
      );
    });
  });

  group('Ad soyad doğrulama testleri', () {
    test('Geçerli ad soyad kabul edilmeli', () {
      expect(Validators.validateFullName('Ayşe Yılmaz'), isNull);
    });

    test('Boş ad soyad reddedilmeli', () {
      expect(
        Validators.validateFullName(''),
        'Ad soyad alanı boş bırakılamaz.',
      );
    });

    test('Yalnızca boşluk içeren ad soyad reddedilmeli', () {
      expect(
        Validators.validateFullName('   '),
        'Ad soyad alanı boş bırakılamaz.',
      );
    });
  });

  group('Şehir doğrulama testleri', () {
    test('Geçerli şehir kabul edilmeli', () {
      expect(Validators.validateCity('Gaziantep'), isNull);
    });

    test('Boş şehir reddedilmeli', () {
      expect(Validators.validateCity(''), 'Şehir alanı boş bırakılamaz.');
    });

    test('Yalnızca boşluk içeren şehir reddedilmeli', () {
      expect(Validators.validateCity('   '), 'Şehir alanı boş bırakılamaz.');
    });
  });

  group('Telefon numarası doğrulama testleri', () {
    test('On haneli telefon numarası kabul edilmeli', () {
      expect(Validators.validatePhone('5551234567'), isNull);
    });

    test('On bir haneli telefon numarası kabul edilmeli', () {
      expect(Validators.validatePhone('05551234567'), isNull);
    });

    test('Dokuz haneli telefon numarası reddedilmeli', () {
      expect(
        Validators.validatePhone('555123456'),
        'Geçerli bir telefon numarası giriniz.',
      );
    });

    test('On iki haneli telefon numarası reddedilmeli', () {
      expect(
        Validators.validatePhone('055512345678'),
        'Geçerli bir telefon numarası giriniz.',
      );
    });

    test('Harf içeren telefon numarası reddedilmeli', () {
      expect(
        Validators.validatePhone('0555abc4567'),
        'Geçerli bir telefon numarası giriniz.',
      );
    });

    test('Boş telefon numarası reddedilmeli', () {
      expect(Validators.validatePhone(''), 'Telefon numarası boş bırakılamaz.');
    });
  });
}
