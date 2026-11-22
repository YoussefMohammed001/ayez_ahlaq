import 'package:ayez_ahlaq/features/splash/presentation/helpers/splash_tagline.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:ayez_ahlaq/shared/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => S.load(const Locale('ar')));

  test('each user type gets its own tagline', () {
    expect(SplashTagline.of(UserType.customer), S().appTagline);
    expect(SplashTagline.of(UserType.barber), S().appTaglineBarber);
    expect(SplashTagline.of(UserType.merchant), S().appTaglineMerchant);
  });

  test('before a type is chosen the general tagline is shown', () {
    expect(SplashTagline.of(null), S().appTagline);
  });

  test('after logging out every type sees the general tagline', () {
    for (final type in [...UserType.values, null]) {
      expect(
        SplashTagline.forSession(type: type, loggedIn: false),
        S().appTagline,
      );
    }
  });

  test('while logged in each type keeps its own tagline', () {
    expect(
      SplashTagline.forSession(type: UserType.merchant, loggedIn: true),
      S().appTaglineMerchant,
    );
    expect(
      SplashTagline.forSession(type: UserType.barber, loggedIn: true),
      S().appTaglineBarber,
    );
  });

  test('the three taglines are different', () {
    expect({
      S().appTagline,
      S().appTaglineBarber,
      S().appTaglineMerchant,
    }, hasLength(3));
  });
}
