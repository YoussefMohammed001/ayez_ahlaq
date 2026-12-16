import 'package:ayez_ahlaq/bootstrap.dart';
import 'package:ayez_ahlaq/core/cache/secure_storage/app_flutter_secure_storage.dart';
import 'package:ayez_ahlaq/core/helpers/user_helpers.dart';
import 'package:ayez_ahlaq/core/routes/app_routes.dart';
import 'package:ayez_ahlaq/core/routes/route_paths.dart';
import 'package:ayez_ahlaq/core/widgets/app_bottom_nav_bar.dart';
import 'package:ayez_ahlaq/core/widgets/filter_chip_row.dart';
import 'package:ayez_ahlaq/core/widgets/primary_cta_button.dart';
import 'package:ayez_ahlaq/env/flavor.dart';
import 'package:ayez_ahlaq/features/merchant/orders/domain/entities/fulfilment_type.dart';
import 'package:ayez_ahlaq/features/merchant/orders/domain/entities/order_status.dart';
import 'package:ayez_ahlaq/features/merchant/orders/presentation/widgets/order_card.dart';
import 'package:ayez_ahlaq/features/merchant/orders/presentation/widgets/order_status_label.dart';
import 'package:ayez_ahlaq/firebase_options_dev.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:ayez_ahlaq/shared/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _strict = bool.fromEnvironment('STRICT', defaultValue: true);
const _memberPhone = '01077777701';
const _password = '123456';

Finder _navTab(String label) => find.descendant(
  of: find.byType(AppBottomNavBar),
  matching: find.text(label),
);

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

Finder _pendingCard() =>
    find.widgetWithText(OrderCard, OrderStatus.pending.label);

Future<void> _tapChip(WidgetTester tester, String label) async {
  final chip = find.text(label);
  final row = find
      .descendant(
        of: find.byType(FilterChipRow<OrderStatus>),
        matching: find.byType(Scrollable),
      )
      .first;
  for (final delta in [250.0, -250.0]) {
    if (chip.evaluate().isNotEmpty) break;
    try {
      await tester.scrollUntilVisible(chip, delta, scrollable: row);
    } catch (_) {}
  }
  await tester.ensureVisible(chip.first);
  await _wait(tester, 1);
  await tester.tap(chip.first, warnIfMissed: false);
  await _wait(tester, 4);
}

Future<void> _tapButton(WidgetTester tester, String label) async {
  final finder = find.widgetWithText(PrimaryCtaButton, label);
  await _waitFor(tester, finder, 'button "$label"');
  await tester.ensureVisible(finder.first);
  await _wait(tester, 1);
  await tester.tap(finder.first, warnIfMissed: false);
  await _wait(tester, 4);
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a sub-merchant handles orders from the screen', (tester) async {
    try {
      await appFlutterSecureStorage.deleteAll();
      await (await SharedPreferences.getInstance()).clear();
      await bootstrap(Flavor.dev, DefaultFirebaseOptions.currentPlatform);
      await _wait(tester, 3);
      await UserHelpers.setUserType(UserType.merchant);
      await binding.convertFlutterSurfaceToImage();

      routes.go(Routes.loginScreen);
      await _wait(tester, 2);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), _memberPhone);
      await tester.enterText(fields.at(1), _password);
      await tester.tap(find.byType(PrimaryCtaButton).first);
      await _waitFor(
        tester,
        find.text(S().subHomeAttendanceTitle),
        'the sub home',
      );
      await _wait(tester, 4);
      await binding.takeScreenshot('ord-01_home');

      await tester.tap(_navTab(S().tabOrders));
      await _waitFor(tester, _pendingCard(), 'a pending order');
      expect(_pendingCard().evaluate().length, greaterThanOrEqualTo(2));
      await binding.takeScreenshot('ord-02_list');

      await _tapChip(tester, OrderStatus.delivered.label);
      await binding.takeScreenshot('ord-03_filtered_delivered');
      expect(_pendingCard(), findsNothing);

      await tester.tap(_navTab(S().tabDashboard));
      await _wait(tester, 3);
      await binding.takeScreenshot('ord-04_home_while_filtered');
      expect(_pendingCard(), findsWidgets);

      await tester.tap(_navTab(S().tabOrders));
      await _wait(tester, 2);
      await _tapChip(tester, S().filterAll);
      await _waitFor(tester, _pendingCard(), 'pending orders again');

      await tester.tap(_pendingCard().first);
      await _waitFor(tester, find.text(S().acceptOrder), 'the accept button');
      await binding.takeScreenshot('ord-05_details_pending');
      await _tapButton(tester, S().acceptOrder);
      await binding.takeScreenshot('ord-06_after_accept');
      expect(find.text(S().acceptOrder), findsNothing);
      expect(find.text(OrderStatus.accepted.label), findsWidgets);

      for (final next in [
        OrderStatus.preparing,
        OrderStatus.readyForPickup,
        OrderStatus.delivered,
      ]) {
        final label = S().moveStatusTo(
          next.labelFor(FulfilmentType.pickupAtBranch),
        );
        await _tapButton(tester, label);
        await binding.takeScreenshot('ord-07_${next.toApi()}');
        expect(find.text(label), findsNothing, reason: 'to ${next.label}');
      }
      expect(find.text(S().statusPickedUpAtBranch), findsWidgets);

      await tester.tap(find.byIcon(Icons.arrow_back_ios).last);
      await _wait(tester, 3);
      await tester.tap(_pendingCard().first);
      await _waitFor(tester, find.text(S().rejectOrder), 'the reject button');
      await tester.tap(find.text(S().rejectOrder));
      await _wait(tester, 2);
      await tester.tap(find.text(S().confirmReject));
      await _wait(tester, 1);
      await binding.takeScreenshot('ord-08_reject_without_reason');
      debugPrint(
        'VISIBLE_TEXTS ${find.byType(Text).evaluate().map((e) => (e.widget as Text).data).toList()}',
      );
      expect(find.text(S().field_required), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, 'out of stock');
      await tester.tap(find.text(S().confirmReject));
      await _wait(tester, 5);
      await binding.takeScreenshot('ord-09_after_reject');
      expect(find.text(S().rejectOrder), findsNothing);
      expect(find.text(OrderStatus.rejected.label), findsWidgets);
    } catch (error, stack) {
      debugPrint('FLOW_ERROR: $error');
      debugPrint('FLOW_STACK: $stack');
      await binding.takeScreenshot('ord-ZZ_failure');
      if (_strict) rethrow;
    }
  });
}
