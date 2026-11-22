import 'package:ayez_ahlaq/core/routes/route_paths.dart';
import 'package:ayez_ahlaq/features/customer/notifications/domain/entities/customer_notification.dart';
import 'package:ayez_ahlaq/features/customer/notifications/presentation/services/customer_notification_tap_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

CustomerNotification _notification(
  String type, {
  String? referenceType,
  String? referenceId,
}) => CustomerNotification(
  id: 1,
  type: type,
  referenceType: referenceType,
  referenceId: referenceId,
  title: 't',
  body: 'b',
  createdAt: DateTime(2026, 11, 14),
);

Future<List<String>> _tap(
  WidgetTester tester,
  CustomerNotification notification,
) async {
  final visited = <String>[];
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(
        path: '/start',
        builder: (context, _) => TextButton(
          onPressed: () => const CustomerNotificationTapRouter().handle(
            context,
            notification,
          ),
          child: const Text('tap'),
        ),
      ),
      for (final path in [
        Routes.customerLoyaltyScreen,
        Routes.customerBookingDetailScreen,
        Routes.customerBookingsScreen,
      ])
        GoRoute(
          path: path,
          builder: (_, state) {
            visited.add('$path:${state.extra}');
            return const SizedBox();
          },
        ),
    ],
  );
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.tap(find.text('tap'));
  await tester.pumpAndSettle();
  return visited;
}

void main() {
  testWidgets(
    'progress, reward earned and reward used open the loyalty cards',
    (tester) async {
      for (final type in [
        'loyalty_progress',
        'loyalty_reward_earned',
        'loyalty_reward_used',
      ]) {
        expect(
          await _tap(
            tester,
            _notification(type, referenceType: 'loyalty', referenceId: '13'),
          ),
          ['${Routes.customerLoyaltyScreen}:null'],
          reason: type,
        );
      }
    },
  );

  testWidgets(
    'the loyalty types still work when the server sends no reference type',
    (tester) async {
      expect(await _tap(tester, _notification('loyalty_progress')), [
        '${Routes.customerLoyaltyScreen}:null',
      ]);
    },
  );

  testWidgets('a free booking opens that booking', (tester) async {
    expect(
      await _tap(
        tester,
        _notification(
          'loyalty_free_applied',
          referenceType: 'booking',
          referenceId: '154',
        ),
      ),
      ['${Routes.customerBookingDetailScreen}:154'],
    );
  });

  testWidgets(
    'a free booking without a reference type still finds the booking',
    (tester) async {
      expect(
        await _tap(
          tester,
          _notification('loyalty_free_applied', referenceId: '154'),
        ),
        ['${Routes.customerBookingDetailScreen}:154'],
      );
    },
  );
}
