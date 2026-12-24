// P-5.1 - Form alanlarının doğrulanması

class Validators {
  Validators._();

  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ad soyad alanı boş bırakılamaz.';
    }

    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'E-posta alanı boş bırakılamaz.';
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Geçerli bir e-posta adresi giriniz.';
    }

    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Telefon numarası boş bırakılamaz.';
    }

    final phoneRegex = RegExp(r'^[0-9]{10,11}$');

    if (!phoneRegex.hasMatch(value.trim())) {
      return 'Geçerli bir telefon numarası giriniz.';
    }

    return null;
  }

  static String? validateCity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Şehir alanı boş bırakılamaz.';
    }

    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Şifre alanı boş bırakılamaz.';
    }

    if (value.length < 8) {
      return 'Şifre en az 8 karakter olmalıdır.';
    }

    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.trim().isEmpty) {
      return 'Şifre alanı boş bırakılamaz.';
    }

    if (value != password) {
      return 'Şifreler eşleşmiyor.';
    }

    return null;
  }
}
