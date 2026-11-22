import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/barber/hours/domain/entities/working_day.dart';
import 'package:ayez_ahlaq/features/barber/hours/domain/repos/i_barber_hours_repo.dart';
import 'package:ayez_ahlaq/features/barber/hours/domain/use_cases/get_barber_hours_use_case.dart';
import 'package:ayez_ahlaq/features/barber/hours/domain/use_cases/update_barber_hours_use_case.dart';
import 'package:ayez_ahlaq/features/barber/hours/presentation/manager/barber_hours_cubit.dart';
import 'package:ayez_ahlaq/features/barber/hours/presentation/pages/barber_hours_screen.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

List<WorkingDay> _week() => [
  for (var dow = 0; dow < 7; dow++)
    WorkingDay(
      dayOfWeek: dow,
      isOpen: dow == 1,
      openTime: dow == 1 ? '09:00' : '10:00',
      closeTime: dow == 1 ? '18:00' : '22:00',
    ),
];

class _Repo implements IBarberHoursRepo {
  List<WorkingDay>? saved;

  @override
  Future<Either<Failure, List<WorkingDay>>> getHours() async => Right(_week());

  @override
  Future<Either<Failure, List<WorkingDay>>> updateHours(
    List<WorkingDay> days,
  ) async {
    saved = days;
    return Right(days);
  }
}

BarberHoursCubit _cubit(_Repo repo) => BarberHoursCubit(
  GetBarberHoursUseCase(repo),
  UpdateBarberHoursUseCase(repo),
);

Future<BarberHoursCubit> _pump(WidgetTester tester, _Repo repo) async {
  await S.load(const Locale('ar'));
  final cubit = _cubit(repo);
  await cubit.loadHours();
  tester.view.physicalSize = const Size(1200, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) => MaterialApp(
        theme: lightTheme,
        home: BlocProvider.value(
          value: cubit,
          child: const BarberHoursScreen(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

void main() {
  test('applying to all days opens the whole week with one range', () async {
    final cubit = _cubit(_Repo());
    await cubit.loadHours();

    cubit.applyToAllDays('11:00', '23:00');

    expect(cubit.state.days.length, 7);
    expect(cubit.state.days.every((d) => d.isOpen), isTrue);
    expect(cubit.state.days.every((d) => d.openTime == '11:00'), isTrue);
    expect(cubit.state.days.every((d) => d.closeTime == '23:00'), isTrue);
  });

  test('a day switched off afterwards stays off', () async {
    final cubit = _cubit(_Repo());
    await cubit.loadHours();

    cubit.applyToAllDays('11:00', '23:00');
    cubit.updateDay(5, (d) => d.copyWith(isOpen: false));

    expect(cubit.state.days.where((d) => !d.isOpen).map((d) => d.dayOfWeek), [
      5,
    ]);
  });

  testWidgets('the card sits above the days and starts from the open day', (
    tester,
  ) async {
    await _pump(tester, _Repo());

    expect(find.text(S().applyHoursToAllTitle), findsOneWidget);
    expect(find.text(S().applyHoursToAllAction), findsOneWidget);
    final cardTop = tester.getTopLeft(find.text(S().applyHoursToAllTitle)).dy;
    final firstDayTop = tester.getTopLeft(find.text(S().openTimeLabel).last).dy;
    expect(cardTop, lessThan(firstDayTop));
  });

  testWidgets('pressing apply opens every day and the saved week carries it', (
    tester,
  ) async {
    final repo = _Repo();
    final cubit = await _pump(tester, repo);
    expect(cubit.state.days.where((d) => d.isOpen).length, 1);

    await tester.tap(find.text(S().applyHoursToAllAction));
    await tester.pumpAndSettle();

    expect(cubit.state.days.every((d) => d.isOpen), isTrue);
    expect(cubit.state.days.every((d) => d.openTime == '09:00'), isTrue);
    expect(cubit.state.days.every((d) => d.closeTime == '18:00'), isTrue);

    await cubit.saveHours();

    expect(repo.saved!.every((d) => d.isOpen && d.openTime == '09:00'), isTrue);
  });
}
