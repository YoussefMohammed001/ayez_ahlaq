import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/barber/loyalty/data/models/barber_loyalty_status_model.dart';
import 'package:ayez_ahlaq/features/barber/loyalty/domain/entities/barber_loyalty_status.dart';
import 'package:ayez_ahlaq/features/barber/loyalty/domain/entities/loyalty_program_state.dart';
import 'package:ayez_ahlaq/features/barber/loyalty/domain/repos/i_barber_loyalty_repo.dart';
import 'package:ayez_ahlaq/features/barber/loyalty/domain/use_cases/get_barber_loyalty_use_case.dart';
import 'package:ayez_ahlaq/features/barber/loyalty/presentation/manager/barber_loyalty_cubit.dart';
import 'package:ayez_ahlaq/features/barber/loyalty/presentation/manager/barber_loyalty_state.dart';
import 'package:ayez_ahlaq/features/barber/loyalty/presentation/widgets/barber_loyalty_details.dart';
import 'package:ayez_ahlaq/features/barber/loyalty/presentation/widgets/barber_loyalty_header.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _active = {
  'enabled': true,
  'state': 'ACTIVE',
  'message': null,
  'visitsRequired': 4,
  'startDate': '2026-11-14',
  'endDate': '2026-12-13',
  'daysLeft': 30,
  'autoRenew': false,
  'customersTracked': 1,
};

const _off = {
  'enabled': false,
  'state': 'NONE',
  'message': 'برنامج الولاء غير مفعّل لمحلك — تواصل مع الإدارة',
  'visitsRequired': 4,
  'startDate': null,
  'endDate': null,
  'daysLeft': null,
  'autoRenew': false,
  'customersTracked': 0,
};

class _FakeRepo implements IBarberLoyaltyRepo {
  Either<Failure, BarberLoyaltyStatus> result = Right(
    BarberLoyaltyStatusModel.fromJson(_active),
  );

  @override
  Future<Either<Failure, BarberLoyaltyStatus>> getStatus() async => result;
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  await S.load(const Locale('ar'));
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) => MaterialApp(
        theme: lightTheme,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
}

void main() {
  group('the status answer', () {
    test('a running program keeps the period and the counts', () {
      final status = BarberLoyaltyStatusModel.fromJson(_active);

      expect(status.isRunning, isTrue);
      expect(status.startDate, DateTime(2026, 11, 14));
      expect(status.endDate, DateTime(2026, 12, 13));
      expect(status.daysLeft, 30);
      expect(status.customersTracked, 1);
      expect(status.autoRenew, isFalse);
    });

    test('a program that was never switched on is not running', () {
      final status = BarberLoyaltyStatusModel.fromJson(_off);

      expect(status.isRunning, isFalse);
      expect(status.state, LoyaltyProgramState.none);
      expect(status.startDate, isNull);
      expect(status.message, contains('تواصل'));
    });

    test('an unknown state is kept apart from active and none', () {
      final status = BarberLoyaltyStatusModel.fromJson({
        ..._active,
        'state': 'EXPIRED',
      });

      expect(status.state, LoyaltyProgramState.other);
      expect(status.isRunning, isFalse);
    });

    test('enabled but not active is not running', () {
      final status = BarberLoyaltyStatusModel.fromJson({
        ..._active,
        'state': 'NONE',
      });

      expect(status.isRunning, isFalse);
    });
  });

  group('the cubit', () {
    test('loading brings the status', () async {
      final cubit = BarberLoyaltyCubit(GetBarberLoyaltyUseCase(_FakeRepo()));

      await cubit.load();

      expect(cubit.state.status, BarberLoyaltyStatusKind.success);
      expect(cubit.state.loyalty!.customersTracked, 1);
    });

    test('a failure keeps the message', () async {
      final repo = _FakeRepo()
        ..result = Left(Failure('offline', null, const {}));
      final cubit = BarberLoyaltyCubit(GetBarberLoyaltyUseCase(repo));

      await cubit.load();

      expect(cubit.state.status, BarberLoyaltyStatusKind.failure);
      expect(cubit.state.errorMessage, 'offline');
    });
  });

  group('the widgets', () {
    testWidgets('a running program explains the rule', (tester) async {
      await _pump(
        tester,
        BarberLoyaltyHeader(
          loyalty: BarberLoyaltyStatusModel.fromJson(_active),
        ),
      );

      expect(find.text(S().barberLoyaltyRunning), findsOneWidget);
      expect(find.text(S().barberLoyaltyRule(4)), findsOneWidget);
    });

    testWidgets('a program that is off shows the server message', (
      tester,
    ) async {
      await _pump(
        tester,
        BarberLoyaltyHeader(loyalty: BarberLoyaltyStatusModel.fromJson(_off)),
      );

      expect(find.text(S().barberLoyaltyOff), findsOneWidget);
      expect(find.textContaining('تواصل مع الإدارة'), findsOneWidget);
    });

    testWidgets('a program that is off without a message shows the hint', (
      tester,
    ) async {
      await _pump(
        tester,
        BarberLoyaltyHeader(
          loyalty: BarberLoyaltyStatusModel.fromJson({
            ..._off,
            'message': null,
          }),
        ),
      );

      expect(find.text(S().barberLoyaltyOffHint), findsOneWidget);
    });

    testWidgets('the details list the period, days left and customers', (
      tester,
    ) async {
      await _pump(
        tester,
        BarberLoyaltyDetails(
          loyalty: BarberLoyaltyStatusModel.fromJson(_active),
        ),
      );

      expect(
        find.text(S().barberLoyaltyPeriodValue('2026-11-14', '2026-12-13')),
        findsOneWidget,
      );
      expect(find.text(S().barberLoyaltyDaysLeftValue(30)), findsOneWidget);
      expect(find.text(S().barberLoyaltyStopped), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });
  });
}
