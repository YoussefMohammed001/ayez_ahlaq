import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/routes/route_paths.dart';
import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/entities/booking.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/entities/booking_settle_decision.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/entities/booking_settle_item.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/entities/booking_status.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/entities/unresolved_bookings_page.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/repos/i_barber_booking_repo.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/use_cases/get_unresolved_bookings_use_case.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/use_cases/settle_bookings_use_case.dart';
import 'package:ayez_ahlaq/features/barber/bookings/presentation/manager/unresolved_bookings_cubit.dart';
import 'package:ayez_ahlaq/features/barber/bookings/presentation/pages/unresolved_bookings_view.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

Booking _booking(int id) => Booking(
  id: id,
  code: 'B$id',
  status: BookingStatus.confirmed,
  barberId: 1,
  barberName: 'barber',
  customerId: 1,
  customerName: 'customer $id',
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
  nextStatuses: const [],
  addons: const [],
);

class _Repo extends Fake implements IBarberBookingRepo {
  List<int> ids = [1, 2];
  final settled = <List<BookingSettleItem>>[];

  @override
  Future<Either<Failure, UnresolvedBookingsPage>> getUnresolvedBookings({
    required int page,
    required int size,
  }) async => Right(
    UnresolvedBookingsPage(
      content: [for (final id in ids) _booking(id)],
      page: 0,
      size: 10,
      totalElements: ids.length,
      totalPages: 1,
    ),
  );

  @override
  Future<Either<Failure, Unit>> settleBookings(
    List<BookingSettleItem> items,
  ) async {
    settled.add(items);
    return const Right(unit);
  }
}

UnresolvedBookingsCubit _cubit(_Repo repo) => UnresolvedBookingsCubit(
  GetUnresolvedBookingsUseCase(repo),
  SettleBookingsUseCase(repo),
);

void main() {
  setUpAll(() => initializeDateFormatting('ar'));

  test(
    'refreshing keeps the decisions of bookings that are still open',
    () async {
      final repo = _Repo();
      final cubit = _cubit(repo);
      await cubit.load();
      cubit.setDecision(1, BookingSettleDecision.approve);
      cubit.setDecision(2, BookingSettleDecision.cancel);
      cubit.setReason(2, 'no show');

      repo.ids = [2, 3];
      await cubit.refresh();

      expect(cubit.state.bookings.map((b) => b.id), [2, 3]);
      expect(cubit.state.decisions, {2: BookingSettleDecision.cancel});
      expect(cubit.state.reasons, {2: 'no show'});
    },
  );

  testWidgets('the row opens the booking details to edit the bill', (
    tester,
  ) async {
    await S.load(const Locale('ar'));
    final repo = _Repo();
    final cubit = _cubit(repo);
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Booking? opened;

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: const UnresolvedBookingsView(),
            ),
          ),
        ),
        GoRoute(
          path: Routes.barberUnresolvedBookingDetailsScreen,
          builder: (_, state) {
            opened = state.extra as Booking;
            return const Scaffold(body: Text('details'));
          },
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
    await tester.pumpAndSettle();

    await tester.tap(find.text(S().unresolvedEditBill).first);
    await tester.pumpAndSettle();

    expect(find.text('details'), findsOneWidget);
    expect(opened!.id, 1);
  });

  testWidgets('settling several bookings asks to confirm with the counts', (
    tester,
  ) async {
    await S.load(const Locale('ar'));
    final repo = _Repo();
    final cubit = _cubit(repo);
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 874),
        builder: (_, _) => MaterialApp(
          theme: lightTheme,
          home: Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: const UnresolvedBookingsView(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    cubit.setDecision(1, BookingSettleDecision.approve);
    cubit.setDecision(2, BookingSettleDecision.cancel);
    await tester.pumpAndSettle();

    await tester.tap(find.text(S().settleSubmitAction));
    await tester.pumpAndSettle();

    expect(find.text(S().settleConfirmBatchMessage(1, 1)), findsOneWidget);
    expect(repo.settled, isEmpty);

    await tester.tap(find.text(S().confirm));
    await tester.pumpAndSettle();

    expect(repo.settled.single.map((item) => item.bookingId), [1, 2]);
  });
}
