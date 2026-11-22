import '../../generated/l10n.dart';

class GreetingLabel {
  const GreetingLabel._();

  static const _morningStartsAt = 5;
  static const _afternoonStartsAt = 12;
  static const _eveningStartsAt = 18;

  static String at(DateTime time) {
    final hour = time.hour;

    if (hour >= _eveningStartsAt || hour < _morningStartsAt) {
      return S().greetingEvening;
    }
    if (hour >= _afternoonStartsAt) return S().greetingAfternoon;
    return S().greeting;
  }

  static String now() => at(DateTime.now());
}
