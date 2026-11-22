import 'package:ayez_ahlaq/core/di/sl.dart';
import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/entities/booking.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/entities/booking_settle_decision.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/entities/booking_settle_item.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/entities/booking_status.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/repos/i_barber_booking_repo.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/use_cases/settle_bookings_use_case.dart';
import 'package:ayez_ahlaq/features/barber/bookings/presentation/manager/booking_settle_cubit.dart';
import 'package:ayez_ahlaq/features/barber/bookings/presentation/manager/booking_settle_state.dart';
import 'package:ayez_ahlaq/features/barber/bookings/presentation/manager/bookings_cubit.dart';
import 'package:ayez_ahlaq/features/barber/bookings/presentation/manager/bookings_state.dart';
import 'package:ayez_ahlaq/features/barber/bookings/presentation/widgets/booking_settle_actions.dart';
import 'package:ayez_ahlaq/features/barber/profile/domain/entities/barber_profile.dart';
import 'package:ayez_ahlaq/features/barber/profile/presentation/manager/barber_profile_cubit.dart';
import 'package:ayez_ahlaq/features/barber/profile/presentation/manager/barber_profile_state.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Booking _booking() => const Booking(
  id: 9,
  code: 'B9',
  status: BookingStatus.confirmed,
  barberId: 1,
  barberName: 'barber',
  customerId: 1,
  customerName: 'customer',
  customerPhone: '01000000000',
  serviceTypeId: 1,
  serviceLabel: 'cut',
  basePrice: 100,
  styleDelta: 0,
  addonsTotal: 0,
  totalPrice: 100,
  durationMinutes: 30,
  bookingDate: '2026-11-10',
  slotTime: '10:00',
  paymentMethod: 'CASH',
  autoSelect: false,
  walkIn: false,
  nextStatuses: [],
  addons: [],
);

class _Repo extends Fake implements IBarberBookingRepo {
  final settled = <List<BookingSettleItem>>[];
  Either<Failure, Unit> answer = const Right(unit);

  @override
  Future<Either<Failure, Unit>> settleBookings(
    List<BookingSettleItem> items,
  ) async {
    settled.add(items);
    return answer;
  }
}

class _Profile extends Cubit<BarberProfileState> implements BarberProfileCubit {
  _Profile(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Bookings extends Cubit<BookingsState> implements BookingsCubit {
  final refreshed = <int>[];

  _Bookings() : super(const BookingsState());

  @override
  Future<Booking?> refreshBooking(int id) async {
    refreshed.add(id);
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

BarberProfileState _profileState({required bool canClose}) =>
    BarberProfileState(
      status: BarberProfileStatus.success,
      profile: BarberProfile(
        id: 1,
        name: 'x',
        phoneNumber: '0100',
        shopId: 3,
        shopName: 'shop',
        owner: canClose,
        active: true,
        servesClients: true,
        mustChangePassword: false,
        rating: 0,
        ratingCount: 0,
      ),
    );

Future<({_Repo repo, _Bookings bookings})> _pump(
  WidgetTester tester, {
  bool canClose = true,
}) async {
  await S.load(const Locale('ar'));
  final repo = _Repo();
  final bookings = _Bookings();
  await sl.reset();
  sl.registerFactory(() => BookingSettleCubit(SettleBookingsUseCase(repo)));
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          body: TextButton(
            onPressed: () => context.push('/details'),
            child: const Text('open'),
          ),
        ),
      ),
      GoRoute(
        path: '/details',
        builder: (_, _) => MultiBlocProvider(
          providers: [
            BlocProvider<BarberProfileCubit>.value(
              value: _Profile(_profileState(canClose: canClose)),
            ),
            BlocProvider<BookingsCubit>.value(value: bookings),
          ],
          child: Scaffold(body: BookingSettleActions(booking: _booking())),
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) =>
          MaterialApp.router(theme: lightTheme, routerConfig: router),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return (repo: repo, bookings: bookings);
}

void main() {
  testWidgets('offers only done and not done', (tester) async {
    await _pump(tester);

    expect(find.text(S().settleApprove), findsOneWidget);
    expect(find.text(S().settleCancel), findsOneWidget);
    expect(find.text(S().settleCancelReasonHint), findsOneWidget);
  });

  testWidgets('done settles the booking as approved and goes back', (
    tester,
  ) async {
    final env = await _pump(tester);

    await tester.tap(find.text(S().settleApprove));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S().confirm));
    await tester.pumpAndSettle();

    expect(env.repo.settled.single.single.bookingId, 9);
    expect(
      env.repo.settled.single.single.decision,
      BookingSettleDecision.approve,
    );
    expect(env.bookings.refreshed, [9]);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('not done settles it as cancelled with the typed reason', (
    tester,
  ) async {
    final env = await _pump(tester);

    await tester.enterText(find.byType(TextField), '  customer did not come ');
    await tester.tap(find.text(S().settleCancel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S().confirm));
    await tester.pumpAndSettle();

    final item = env.repo.settled.single.single;
    expect(item.decision, BookingSettleDecision.cancel);
    expect(item.reason, 'customer did not come');
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a rejected settle keeps the barber on the screen', (
    tester,
  ) async {
    final env = await _pump(tester);
    env.repo.answer = Left(Failure('server says no', 400, const {}));

    await tester.tap(find.text(S().settleApprove));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S().confirm));
    await tester.pumpAndSettle();

    expect(find.text('open'), findsNothing);
    expect(env.bookings.refreshed, isEmpty);
  });

  testWidgets(
    'done asks for confirmation first and nothing is sent until then',
    (tester) async {
      final env = await _pump(tester);

      await tester.tap(find.text(S().settleApprove));
      await tester.pumpAndSettle();

      expect(find.text(S().settleConfirmTitle), findsOneWidget);
      expect(find.text(S().settleConfirmDoneMessage), findsOneWidget);
      expect(env.repo.settled, isEmpty);

      await tester.tap(find.text(S().cancel));
      await tester.pumpAndSettle();

      expect(env.repo.settled, isEmpty);
      expect(find.text('open'), findsNothing);
    },
  );

  testWidgets('not done warns that the booking is cancelled', (tester) async {
    final env = await _pump(tester);

    await tester.tap(find.text(S().settleCancel));
    await tester.pumpAndSettle();

    expect(find.text(S().settleConfirmNotDoneMessage), findsOneWidget);
    expect(env.repo.settled, isEmpty);
  });

  testWidgets('someone who cannot close bookings sees nothing', (tester) async {
    await _pump(tester, canClose: false);

    expect(find.text(S().settleApprove), findsNothing);
    expect(find.text(S().settleCancel), findsNothing);
  });

  test('the cubit sends no reason when it is blank', () async {
    final repo = _Repo();
    final cubit = BookingSettleCubit(SettleBookingsUseCase(repo));

    await cubit.submit(5, BookingSettleDecision.cancel, reason: '   ');

    expect(repo.settled.single.single.reason, isNull);
    expect(cubit.state.status, BookingSettleStatus.success);
  });
}
