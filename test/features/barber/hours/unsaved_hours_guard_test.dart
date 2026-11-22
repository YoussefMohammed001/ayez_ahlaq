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
import 'package:go_router/go_router.dart';

List<WorkingDay> _week() => [
  for (var dow = 0; dow < 7; dow++)
    WorkingDay(
      dayOfWeek: dow,
      isOpen: dow == 1,
      openTime: '09:00',
      closeTime: '18:00',
    ),
];

class _Repo implements IBarberHoursRepo {
  @override
  Future<Either<Failure, List<WorkingDay>>> getHours() async => Right(_week());

  @override
  Future<Either<Failure, List<WorkingDay>>> updateHours(
    List<WorkingDay> days,
  ) async => Right(days);
}

Future<BarberHoursCubit> _pump(WidgetTester tester) async {
  await S.load(const Locale('ar'));
  final repo = _Repo();
  final cubit = BarberHoursCubit(
    GetBarberHoursUseCase(repo),
    UpdateBarberHoursUseCase(repo),
  );
  await cubit.loadHours();
  tester.view.physicalSize = const Size(1200, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          body: TextButton(
            onPressed: () => context.push('/hours'),
            child: const Text('open hours'),
          ),
        ),
      ),
      GoRoute(
        path: '/hours',
        builder: (_, _) =>
            BlocProvider.value(value: cubit, child: const BarberHoursScreen()),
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
  await tester.tap(find.text('open hours'));
  await tester.pumpAndSettle();
  return cubit;
}

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.arrow_back_ios));
  await tester.pumpAndSettle();
}

void main() {
  test('a freshly loaded week has nothing unsaved', () async {
    final repo = _Repo();
    final cubit = BarberHoursCubit(
      GetBarberHoursUseCase(repo),
      UpdateBarberHoursUseCase(repo),
    );

    await cubit.loadHours();

    expect(cubit.state.hasUnsavedChanges, isFalse);
  });

  test('editing marks it unsaved and saving clears it', () async {
    final repo = _Repo();
    final cubit = BarberHoursCubit(
      GetBarberHoursUseCase(repo),
      UpdateBarberHoursUseCase(repo),
    );
    await cubit.loadHours();

    cubit.updateDay(3, (d) => d.copyWith(isOpen: true));
    expect(cubit.state.hasUnsavedChanges, isTrue);

    await cubit.saveHours();
    expect(cubit.state.hasUnsavedChanges, isFalse);
  });

  test('editing back to the saved values is not a change', () async {
    final repo = _Repo();
    final cubit = BarberHoursCubit(
      GetBarberHoursUseCase(repo),
      UpdateBarberHoursUseCase(repo),
    );
    await cubit.loadHours();

    cubit.updateDay(1, (d) => d.copyWith(openTime: '10:00'));
    cubit.updateDay(1, (d) => d.copyWith(openTime: '09:00'));

    expect(cubit.state.hasUnsavedChanges, isFalse);
  });

  testWidgets('leaving without edits goes straight back', (tester) async {
    await _pump(tester);

    await _back(tester);

    expect(find.text('open hours'), findsOneWidget);
    expect(find.text(S().unsavedChangesTitle), findsNothing);
  });

  testWidgets('leaving with edits asks first and can stay', (tester) async {
    final cubit = await _pump(tester);
    cubit.applyToAllDays('10:00', '23:00');
    await tester.pumpAndSettle();

    await _back(tester);

    expect(find.text(S().unsavedChangesTitle), findsOneWidget);

    await tester.tap(find.text(S().keepEditing));
    await tester.pumpAndSettle();

    expect(find.text(S().unsavedChangesTitle), findsNothing);
    expect(find.text('open hours'), findsNothing);
    expect(cubit.state.days.every((d) => d.openTime == '10:00'), isTrue);
  });

  testWidgets('leaving with edits can discard them and go back', (
    tester,
  ) async {
    final cubit = await _pump(tester);
    cubit.applyToAllDays('10:00', '23:00');
    await tester.pumpAndSettle();

    await _back(tester);
    await tester.tap(find.text(S().discardChanges));
    await tester.pumpAndSettle();

    expect(find.text('open hours'), findsOneWidget);
  });

  testWidgets('after saving, leaving does not ask', (tester) async {
    final cubit = await _pump(tester);
    cubit.applyToAllDays('10:00', '23:00');
    await cubit.saveHours();
    await tester.pumpAndSettle();

    await _back(tester);

    expect(find.text(S().unsavedChangesTitle), findsNothing);
    expect(find.text('open hours'), findsOneWidget);
  });
}
