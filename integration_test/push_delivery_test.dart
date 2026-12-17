import 'package:ayez_ahlaq/bootstrap.dart';
import 'package:ayez_ahlaq/core/cache/preferences_storage/preferences_storage.dart';
import 'package:ayez_ahlaq/core/cache/preferences_storage/preferences_storage_keys.dart';
import 'package:ayez_ahlaq/core/cache/secure_storage/app_flutter_secure_storage.dart';
import 'package:ayez_ahlaq/core/di/services_locator.dart';
import 'package:ayez_ahlaq/core/helpers/user_helpers.dart';
import 'package:ayez_ahlaq/core/routes/app_routes.dart';
import 'package:ayez_ahlaq/core/routes/route_paths.dart';
import 'package:ayez_ahlaq/core/widgets/primary_cta_button.dart';
import 'package:ayez_ahlaq/env/flavor.dart';
import 'package:ayez_ahlaq/features/barber/auth/domain/entities/barber_account_kind.dart';
import 'package:ayez_ahlaq/firebase_options_dev.dart';
import 'package:ayez_ahlaq/shared/user_type.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _role = String.fromEnvironment('PUSH_ROLE', defaultValue: 'owner');
const _holdSeconds = int.fromEnvironment('HOLD_SECONDS', defaultValue: 240);
const _password = '1234567';

Future<void> _wait(WidgetTester tester, int seconds) async {
  for (var i = 0; i < seconds * 4; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('stay logged in and wait for pushes ($_role)', (tester) async {
    final isMember = _role == 'member';
    await appFlutterSecureStorage.deleteAll();
    await (await SharedPreferences.getInstance()).clear();
    await bootstrap(Flavor.dev, DefaultFirebaseOptions.currentPlatform);
    await _wait(tester, 3);
    await UserHelpers.setUserType(UserType.barber);
    await UserHelpers.setBarberAccountKind(
      isMember ? BarberAccountKind.teamMember : BarberAccountKind.owner,
    );
    final prefs = sl<PreferencesStorage>();
    await prefs.putBoolean(
      key: PreferencesKeys.barberOwnerTourSeen,
      value: true,
    );
    await prefs.putBoolean(
      key: PreferencesKeys.barberTeamTourSeen,
      value: true,
    );
    routes.go(Routes.barberLoginScreen);
    await _wait(tester, 2);
    final fields = find.byType(TextField);
    await tester.enterText(
      fields.at(0),
      isMember ? '01114151413' : '01008451421',
    );
    await tester.enterText(fields.at(1), _password);
    await tester.tap(find.byType(PrimaryCtaButton).first);
    await _wait(tester, 10);
    FirebaseMessaging.onMessage.listen((message) {
      debugPrint(
        'PUSH_RECEIVED title=${message.notification?.title} '
        'body=${message.notification?.body} data=${message.data}',
      );
    });
    final token = await FirebaseMessaging.instance.getToken();
    debugPrint('PUSH_TOKEN_PRESENT ${token != null}');
    debugPrint('PUSH_READY $_role');
    await _wait(tester, _holdSeconds);
    debugPrint('PUSH_DONE $_role');
  });
}
