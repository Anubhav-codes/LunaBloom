class OnboardingValidation {
  const OnboardingValidation._();

  static const int minCycleLengthDays = 21;
  static const int maxCycleLengthDays = 45;
  static const int minPeriodLengthDays = 1;
  static const int maxPeriodLengthDays = 10;
  static const int maxLastPeriodAgeDays = 370;

  static String? validateLastPeriodStart(DateTime? value, DateTime now) {
    if (value == null) {
      return 'Enter a date as YYYY-MM-DD.';
    }

    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(value.year, value.month, value.day);
    if (date.isAfter(today)) {
      return 'Choose today or an earlier date.';
    }

    if (date.isBefore(
      today.subtract(const Duration(days: maxLastPeriodAgeDays)),
    )) {
      return 'Choose a date within the last year.';
    }

    return null;
  }

  static String? validateCycleLength(int? value) {
    if (value == null) {
      return 'Enter your usual cycle length.';
    }

    if (value < minCycleLengthDays || value > maxCycleLengthDays) {
      return 'Use a value from 21 to 45 days.';
    }

    return null;
  }

  static String? validatePeriodLength(int? value) {
    if (value == null) {
      return 'Enter your usual period length.';
    }

    if (value < minPeriodLengthDays || value > maxPeriodLengthDays) {
      return 'Use a value from 1 to 10 days.';
    }

    return null;
  }
}
