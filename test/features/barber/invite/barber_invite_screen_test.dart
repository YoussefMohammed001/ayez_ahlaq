import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/barber/invite/domain/entities/barber_invite.dart';
import 'package:ayez_ahlaq/features/barber/invite/domain/repos/i_barber_invite_repo.dart';
import 'package:ayez_ahlaq/features/barber/invite/domain/use_cases/get_barber_invite_use_case.dart';
import 'package:ayez_ahlaq/features/barber/invite/domain/use_cases/regenerate_barber_invite_use_case.dart';
import 'package:ayez_ahlaq/features/barber/invite/presentation/manager/barber_invite_cubit.dart';
import 'package:ayez_ahlaq/features/barber/invite/presentation/pages/barber_invite_screen.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements IBarberInviteRepo {
  BarberInvite invite = const BarberInvite(
    code: 'UXEBKV4',
    url: 'https://example.test/i/UXEBKV4',
    favoriteCount: 3,
  );
  int regenerated = 0;

  @override
  Future<Either<Failure, BarberInvite>> getInvite() async => Right(invite);

  @override
  Future<Either<Failure, BarberInvite>> regenerateInvite() async {
    regenerated++;
    invite = const BarberInvite(
      code: 'NAWNKJT',
      url: 'https://example.test/i/NAWNKJT',
      favoriteCount: 0,
    );
    return Right(invite);
  }
}

Future<_Repo> _pump(WidgetTester tester, {int favorites = 3}) async {
  await S.load(const Locale('ar'));
  final repo = _Repo()
    ..invite = BarberInvite(
      code: 'UXEBKV4',
      url: 'https://example.test/i/UXEBKV4',
      favoriteCount: favorites,
    );
  final cubit = BarberInviteCubit(
    GetBarberInviteUseCase(repo),
    RegenerateBarberInviteUseCase(repo),
  );
  tester.view.physicalSize = const Size(1200, 3600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) => MaterialApp(
        theme: lightTheme,
        home: BlocProvider.value(
          value: cubit..loadInvite(),
          child: const BarberInviteScreen(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('the code is shown character by character, no link', (
    tester,
  ) async {
    await _pump(tester);

    for (final character in 'UXEBKV4'.split('')) {
      expect(find.text(character), findsWidgets);
    }
    expect(find.textContaining('https://'), findsNothing);
    expect(find.text(S().inviteCodeLabel), findsOneWidget);
  });

  testWidgets('it explains how it works', (tester) async {
    await _pump(tester);

    expect(find.text(S().inviteStepsTitle), findsOneWidget);
    expect(find.text(S().inviteStepShare), findsOneWidget);
    expect(find.text(S().inviteStepEnter), findsOneWidget);
    expect(find.text(S().inviteStepDone), findsOneWidget);
  });

  testWidgets('the count reads naturally for any number', (tester) async {
    await _pump(tester, favorites: 0);
    expect(find.text('لم يضفك أحد بالكود بعد'), findsOneWidget);

    await _pump(tester, favorites: 1);
    expect(find.text('عميل واحد أضافك بالكود'), findsOneWidget);

    await _pump(tester, favorites: 7);
    expect(find.text('7 عملاء أضافوك بالكود'), findsOneWidget);

    await _pump(tester, favorites: 12);
    expect(find.text('12 عميل أضافوك بالكود'), findsOneWidget);
  });

  testWidgets('copying puts the bare code on the clipboard', (tester) async {
    await _pump(tester);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.tap(find.text(S().copyInviteCode));
    await tester.pump();

    expect(copied, 'UXEBKV4');
  });

  testWidgets('a new code replaces the old one after confirming', (
    tester,
  ) async {
    final repo = await _pump(tester);

    await tester.tap(find.text(S().regenerateInviteTitle));
    await tester.pumpAndSettle();
    expect(find.text(S().regenerateInviteConfirm), findsOneWidget);

    await tester.tap(find.text(S().regenerateInviteTitle).last);
    await tester.pumpAndSettle();

    expect(repo.regenerated, 1);
    expect(find.text('N'), findsWidgets);
    expect(find.text('X'), findsNothing);
  });

  testWidgets('cancelling the confirmation keeps the code', (tester) async {
    final repo = await _pump(tester);

    await tester.tap(find.text(S().regenerateInviteTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S().cancel));
    await tester.pumpAndSettle();

    expect(repo.regenerated, 0);
    expect(find.text('X'), findsWidgets);
  });
}
