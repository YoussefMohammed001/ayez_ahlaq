import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/routes/route_paths.dart';
import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/customer/favorites/domain/entities/favorite_barber.dart';
import 'package:ayez_ahlaq/features/customer/favorites/domain/repos/i_customer_favorites_repo.dart';
import 'package:ayez_ahlaq/features/customer/favorites/domain/use_cases/get_favorites_use_case.dart';
import 'package:ayez_ahlaq/features/customer/favorites/domain/use_cases/remove_favorite_use_case.dart';
import 'package:ayez_ahlaq/features/customer/favorites/presentation/manager/favorites_cubit.dart';
import 'package:ayez_ahlaq/features/customer/favorites/presentation/pages/favorites_screen.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _Repo extends Fake implements ICustomerFavoritesRepo {
  @override
  Future<Either<Failure, List<FavoriteBarber>>> getFavorites() async =>
      const Right([]);
}

Future<void> _pump(WidgetTester tester) async {
  await S.load(const Locale('ar'));
  final repo = _Repo();
  final cubit = FavoritesCubit(
    GetFavoritesUseCase(repo),
    RemoveFavoriteUseCase(repo),
  );
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) =>
            BlocProvider.value(value: cubit, child: const FavoritesScreen()),
      ),
      GoRoute(
        path: Routes.customerEnterInviteCodeScreen,
        builder: (_, _) => const Scaffold(body: Text('enter code screen')),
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
}

void main() {
  testWidgets('the app bar offers to add a barber by code', (tester) async {
    await _pump(tester);

    await tester.tap(find.byIcon(Icons.vpn_key_rounded).first);
    await tester.pumpAndSettle();

    expect(find.text('enter code screen'), findsOneWidget);
  });

  testWidgets('the empty state explains and offers the code too', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text(S().noFavoritesYet), findsOneWidget);
    expect(find.text(S().haveInviteCodeHint), findsOneWidget);

    await tester.tap(find.text(S().addByCodeAction).last);
    await tester.pumpAndSettle();

    expect(find.text('enter code screen'), findsOneWidget);
  });
}
