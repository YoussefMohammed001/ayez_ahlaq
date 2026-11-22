import 'package:ayez_ahlaq/core/di/sl.dart';
import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/routes/route_paths.dart';
import 'package:ayez_ahlaq/core/session/session_scope.dart';
import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/entities/unresolved_bookings_page.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/repos/i_barber_booking_repo.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/use_cases/get_unresolved_count_use_case.dart';
import 'package:ayez_ahlaq/features/barber/bookings/presentation/manager/unresolved_nudge_cubit.dart';
import 'package:ayez_ahlaq/features/barber/bookings/presentation/widgets/unresolved_bookings_nudge.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _Repo extends Fake implements IBarberBookingRepo {
  final int total;

  _Repo(this.total);

  @override
  Future<Either<Failure, UnresolvedBookingsPage>> getUnresolvedBookings({
    required int page,
    required int size,
  }) async => Right(
    UnresolvedBookingsPage(
      content: const [],
      page: 0,
      size: 1,
      totalElements: total,
      totalPages: total,
    ),
  );
}

Future<void> _pump(WidgetTester tester, {required int total}) async {
  await S.load(const Locale('ar'));
  await sl.reset();
  SessionScope.reset();
  addTearDown(SessionScope.reset);
  sl.registerFactory(
    () => UnresolvedNudgeCubit(
      GetUnresolvedCountUseCase(_Repo(total)),
      () => DateTime(2026, 11, 17, 11),
    ),
  );
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => UnresolvedBookingsNudge.checkAndShow(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.barberUnresolvedBookingsScreen,
        builder: (_, _) => const Scaffold(body: Text('unresolved screen')),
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
}

void main() {
  testWidgets('asks the barber to settle with the number', (tester) async {
    await _pump(tester, total: 4);

    expect(find.text(S().unresolvedNudgeTitle), findsOneWidget);
    expect(find.text(S().unresolvedNudgeMessage(4)), findsOneWidget);
  });

  testWidgets('settle now opens the unresolved bookings', (tester) async {
    await _pump(tester, total: 4);

    await tester.tap(find.text(S().unresolvedNudgeConfirm));
    await tester.pumpAndSettle();

    expect(find.text('unresolved screen'), findsOneWidget);
  });

  testWidgets('later just closes the dialog', (tester) async {
    await _pump(tester, total: 4);

    await tester.tap(find.text(S().unresolvedNudgeLater));
    await tester.pumpAndSettle();

    expect(find.text('unresolved screen'), findsNothing);
    expect(find.text(S().unresolvedNudgeTitle), findsNothing);
  });

  testWidgets('nothing is shown when there is nothing to settle', (
    tester,
  ) async {
    await _pump(tester, total: 0);

    expect(find.text(S().unresolvedNudgeTitle), findsNothing);
  });
}
