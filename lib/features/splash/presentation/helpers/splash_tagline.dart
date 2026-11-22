import '../../../../generated/l10n.dart';
import '../../../../shared/user_type.dart';

class SplashTagline {
  const SplashTagline._();

  static String of(UserType? type) => switch (type) {
    UserType.barber => S().appTaglineBarber,
    UserType.merchant => S().appTaglineMerchant,
    UserType.customer || null => S().appTagline,
  };

  static String forSession({required UserType? type, required bool loggedIn}) =>
      loggedIn ? of(type) : S().appTagline;
}
