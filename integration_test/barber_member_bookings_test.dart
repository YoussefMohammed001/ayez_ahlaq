import 'dart:convert';
import 'dart:io';

import 'package:ayez_ahlaq/bootstrap.dart';
import 'package:ayez_ahlaq/core/cache/secure_storage/app_flutter_secure_storage.dart';
import 'package:ayez_ahlaq/core/di/services_locator.dart';
import 'package:ayez_ahlaq/core/cache/preferences_storage/preferences_storage_keys.dart';
import 'package:ayez_ahlaq/core/cache/preferences_storage/preferences_storage.dart';
import 'package:ayez_ahlaq/core/helpers/user_helpers.dart';
import 'package:ayez_ahlaq/core/routes/app_routes.dart';
import 'package:ayez_ahlaq/core/routes/route_paths.dart';
import 'package:ayez_ahlaq/core/widgets/primary_cta_button.dart';
import 'package:ayez_ahlaq/env/flavor.dart';
import 'package:ayez_ahlaq/features/barber/auth/domain/entities/barber_account_kind.dart';
import 'package:ayez_ahlaq/features/barber/bookings/presentation/widgets/booking_row.dart';
import 'package:ayez_ahlaq/firebase_options_dev.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:ayez_ahlaq/shared/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _strict = bool.fromEnvironment('STRICT', defaultValue: true);
const _base = 'https://ayezahlaq.com/ayezAhlaqApi/api';
const _memberPhone = '01114151413';
const _ownerPhone = '01008451421';
const _password = '1234567';

Future<void> _wait(WidgetTester tester, [int seconds = 2]) async {
  for (var i = 0; i < seconds * 4; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

Future<void> _waitFor(WidgetTester tester, Finder finder, String what) async {
  for (var i = 0; i < 40 * 4; i++) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Timed out waiting for: $what');
}

Future<dynamic> _call(
  String method,
  String path, {
  String? token,
  Map<String, dynamic>? body,
}) async {
  final client = HttpClient();
  final request = await client.openUrl(method, Uri.parse('$_base/$path'));
  request.headers.set('Content-Type', 'application/json');
  request.headers.set('X-Client', 'MOBILE');
  if (token != null) request.headers.set('Authorization', 'Bearer $token');
  if (body != null) request.add(utf8.encode(jsonEncode(body)));
  final response = await request.close();
  final text = await response.transform(utf8.decoder).join();
  client.close();
  return jsonDecode(text);
}

Future<void> _ownerConfirmsEveryPending() async {
  final login = await _call(
    'POST',
    'barber/login',
    body: {'identifier': _ownerPhone, 'password': _password},
  );
  final token = login['data']['token'] as String;
  final pending = await _call('GET', 'barber/booking/pending', token: token);
  final data = pending['data'];
  final items = (data is Map ? data['content'] : data) as List;
  for (final item in items) {
    final result = await _call(
      'PUT',
      'barber/booking/${item['id']}/confirm',
      token: token,
    );
    debugPrint('OWNER_CONFIRMED ${item['code']} ${result['message']}');
  }
}

Future<void> _tapButton(WidgetTester tester, String label) async {
  final finder = find.widgetWithText(PrimaryCtaButton, label);
  await _waitFor(tester, finder, 'button "$label"');
  await tester.ensureVisible(finder.first);
  await _wait(tester, 1);
  await tester.tap(finder.first, warnIfMissed: false);
  await _wait(tester, 4);
}

Future<void> _press(WidgetTester tester, String label) async {
  final finder = find.widgetWithText(PrimaryCtaButton, label);
  await _waitFor(tester, finder, 'button "$label"');
  tester.widget<PrimaryCtaButton>(finder.first).onPressed!();
  await _wait(tester, 5);
}

Future<void> _openFirstPending(WidgetTester tester) async {
  await _waitFor(tester, find.byType(BookingRow), 'a pending booking');
  await tester.tap(find.byType(BookingRow).first);
  await _waitFor(tester, find.text(S().confirmBooking), 'the confirm button');
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a barber team member handles bookings', (tester) async {
    try {
      await appFlutterSecureStorage.deleteAll();
      await (await SharedPreferences.getInstance()).clear();
      await bootstrap(Flavor.dev, DefaultFirebaseOptions.currentPlatform);
      await _wait(tester, 3);
      await UserHelpers.setUserType(UserType.barber);
      await UserHelpers.setBarberAccountKind(BarberAccountKind.teamMember);
      final prefs = sl<PreferencesStorage>();
      await prefs.putBoolean(
        key: PreferencesKeys.barberOwnerTourSeen,
        value: true,
      );
      await prefs.putBoolean(
        key: PreferencesKeys.barberTeamTourSeen,
        value: true,
      );
      await binding.convertFlutterSurfaceToImage();

      routes.go(Routes.barberLoginScreen);
      await _wait(tester, 2);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), _memberPhone);
      await tester.enterText(fields.at(1), _password);
      await tester.tap(find.byType(PrimaryCtaButton).first);
      await _wait(tester, 10);
      await binding.takeScreenshot('mem-01_home');

      await tester.tap(find.byIcon(Icons.event_available_rounded).first);
      await _wait(tester, 4);
      await binding.takeScreenshot('mem-02_pending_list');
      final before = find.byType(BookingRow).evaluate().length;
      debugPrint('PENDING_BEFORE $before');
      expect(before, greaterThanOrEqualTo(3));

      await _openFirstPending(tester);
      await _tapButton(tester, S().confirmBooking);
      await binding.takeScreenshot('mem-03_after_confirm');
      expect(find.text(S().confirmBooking), findsNothing);

      await tester.tap(find.byIcon(Icons.arrow_back_ios).last);
      await _wait(tester, 3);
      await _waitFor(tester, find.byType(BookingRow), 'pending list');
      debugPrint(
        'PENDING_AFTER_CONFIRM ${find.byType(BookingRow).evaluate().length}',
      );
      expect(find.byType(BookingRow).evaluate().length, before - 1);

      await _openFirstPending(tester);
      await tester.tap(find.text(S().rejectBooking));
      await _wait(tester, 2);
      await _press(tester, S().confirmReject);
      await binding.takeScreenshot('mem-04_reject_without_reason');
      expect(find.text(S().field_required), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'busy');
      await _press(tester, S().confirmReject);
      await binding.takeScreenshot('mem-05_after_reject');
      expect(find.text(S().rejectBooking), findsNothing);

      await tester.tap(find.byIcon(Icons.arrow_back_ios).last);
      await _wait(tester, 3);
      await _openFirstPending(tester);
      await _ownerConfirmsEveryPending();
      await _press(tester, S().confirmBooking);
      await binding.takeScreenshot('mem-06_stale_confirm');
      debugPrint(
        'STALE_TEXTS ${find.byType(Text).evaluate().map((e) => (e.widget as Text).data).toList()}',
      );
      expect(
        find.widgetWithText(PrimaryCtaButton, S().confirmBooking),
        findsNothing,
      );
    } catch (error, stack) {
      debugPrint('FLOW_ERROR: $error');
      debugPrint('FLOW_STACK: $stack');
      await binding.takeScreenshot('mem-ZZ_failure');
      if (_strict) rethrow;
    }
  });
}
