// P-6.2 - Hayvan yaş hesaplama ve gösterim işlemleri

class AnimalAgeHelper {
  AnimalAgeHelper._();

  static DateTime _dateOnly(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  static int _lastDayOfMonth(int year, int month) {
    return DateTime.utc(year, month + 1, 0).day;
  }

  // Tamamlanmış yaşı yıl olarak hesaplar.
  static int? calculateAgeInYears(
    DateTime? birthDate, {
    DateTime? referenceDate,
  }) {
    if (birthDate == null) return null;

    final birth = _dateOnly(birthDate);
    final today = _dateOnly(referenceDate ?? DateTime.now());

    if (birth.isAfter(today)) return null;

    int years = today.year - birth.year;

    final lastDay = _lastDayOfMonth(today.year, birth.month);

    final birthday = DateTime.utc(
      today.year,
      birth.month,
      birth.day.clamp(1, lastDay).toInt(),
    );

    if (today.isBefore(birthday)) {
      years--;
    }

    return years;
  }

  // Tamamlanmış yaşı ay olarak hesaplar.
  static int? calculateAgeInMonths(
    DateTime? birthDate, {
    DateTime? referenceDate,
  }) {
    if (birthDate == null) return null;

    final birth = _dateOnly(birthDate);
    final today = _dateOnly(referenceDate ?? DateTime.now());

    if (birth.isAfter(today)) return null;

    int months = (today.year - birth.year) * 12;
    months += today.month - birth.month;

    final lastDay = _lastDayOfMonth(today.year, today.month);

    final anniversaryDay = birth.day.clamp(1, lastDay).toInt();

    if (today.day < anniversaryDay) {
      months--;
    }

    return months;
  }

  // Hayvan yaşını kullanıcıya Türkçe olarak gösterir.
  static String formatAge(DateTime? birthDate, {DateTime? referenceDate}) {
    final today = referenceDate ?? DateTime.now();

    final years = calculateAgeInYears(birthDate, referenceDate: today);

    if (years == null) {
      return 'Yaşı bilinmiyor';
    }

    if (years >= 1) {
      return '$years yaşında';
    }

    final months = calculateAgeInMonths(birthDate, referenceDate: today);

    if (months == null) {
      return 'Yaşı bilinmiyor';
    }

    if (months == 0) {
      return '1 aydan küçük';
    }

    return '$months aylık';
  }
}
