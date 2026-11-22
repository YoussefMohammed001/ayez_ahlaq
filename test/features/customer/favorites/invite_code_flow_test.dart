import 'package:ayez_ahlaq/core/cache/preferences_storage/preferences_storage.dart';
import 'package:ayez_ahlaq/core/cache/secure_storage/secure_storage.dart';
import 'package:ayez_ahlaq/core/constants/strings.dart';
import 'package:ayez_ahlaq/core/di/sl.dart';
import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/routes/route_paths.dart';
import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/customer/favorites/domain/entities/barber_invite_preview.dart';
import 'package:ayez_ahlaq/features/customer/favorites/domain/entities/favorite_barber.dart';
import 'package:ayez_ahlaq/features/customer/favorites/domain/repos/i_customer_favorites_repo.dart';
import 'package:ayez_ahlaq/features/customer/favorites/domain/services/invite_code_parser.dart';
import 'package:ayez_ahlaq/features/customer/favorites/domain/use_cases/add_favorite_via_invite_use_case.dart';
import 'package:ayez_ahlaq/features/customer/favorites/domain/use_cases/get_favorites_use_case.dart';
import 'package:ayez_ahlaq/features/customer/favorites/domain/use_cases/remove_favorite_use_case.dart';
import 'package:ayez_ahlaq/features/customer/favorites/presentation/manager/add_by_invite_code_cubit.dart';
import 'package:ayez_ahlaq/features/customer/favorites/presentation/manager/add_by_invite_code_state.dart';
import 'package:ayez_ahlaq/features/customer/favorites/presentation/manager/favorites_cubit.dart';
import 'package:ayez_ahlaq/features/customer/favorites/presentation/pages/enter_invite_code_screen.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/in_memory_secure_storage.dart';

const _barber = FavoriteBarber(
  barberId: 2000026,
  barberName: 'حلاق تجربة',
  shopId: 30,
  shopName: 'صالون التجربة',
  rating: 4.5,
  ratingCount: 2,
  viaInvite: true,
);

class _Repo extends Fake implements ICustomerFavoritesRepo {
  final sentCodes = <String>[];
  Either<Failure, FavoriteBarber> answer = const Right(_barber);

  @override
  Future<Either<Failure, FavoriteBarber>> addFavoriteViaInvite(
    String inviteCode,
  ) async {
    sentCodes.add(inviteCode);
    return answer;
  }

  @override
  Future<Either<Failure, List<FavoriteBarber>>> getFavorites() async =>
      const Right([]);

  @override
  Future<Either<Failure, BarberInvitePreview>> getInvitePreview(String code) =>
      throw UnimplementedError();
}

AddByInviteCodeCubit _cubit(_Repo repo) =>
    AddByInviteCodeCubit(AddFavoriteViaInviteUseCase(repo));

void main() {
  setUpAll(() async {
    AppStrings.baseUrl = 'https://example.test/api';
    await S.load(const Locale('ar'));
  });

  group('the code parser', () {
    test('trims, uppercases and keeps letters and digits', () {
      expect(InviteCodeParser.normalize('  uxebkv4 '), 'UXEBKV4');
      expect(InviteCodeParser.normalize('UXE-BKV 4'), 'UXEBKV4');
    });

    test('takes the code from a pasted link', () {
      expect(
        InviteCodeParser.normalize('https://gobeeeg.com/i/UXEBKV4'),
        'UXEBKV4',
      );
      expect(
        InviteCodeParser.normalize('https://gobeeeg.com/i/uxebkv4?x=1'),
        'UXEBKV4',
      );
    });

    test('a complete code is between four and twelve characters', () {
      expect(InviteCodeParser.isComplete('ABC'), isFalse);
      expect(InviteCodeParser.isComplete('ABCD'), isTrue);
      expect(InviteCodeParser.isComplete('UXEBKV4'), isTrue);
      expect(InviteCodeParser.isComplete('A' * 13), isFalse);
    });
  });

  group('the cubit', () {
    test('adds the barber with the cleaned code', () async {
      final repo = _Repo();
      final cubit = _cubit(repo);

      await cubit.submit(' uxe bkv4 ');

      expect(repo.sentCodes, ['UXEBKV4']);
      expect(cubit.state.status, AddByInviteCodeStatus.success);
      expect(cubit.state.added, _barber);
    });

    test('a short code never reaches the server', () async {
      final repo = _Repo();
      final cubit = _cubit(repo);

      await cubit.submit('ab');

      expect(repo.sentCodes, isEmpty);
      expect(cubit.state.errorMessage, S().inviteCodeTooShort);
    });

    test('an unknown code says it is wrong or expired', () async {
      final repo = _Repo()
        ..answer = Left(Failure('رابط الدعوة غير موجود', 404, const {}));
      final cubit = _cubit(repo);

      await cubit.submit('ZZZZZZ');

      expect(cubit.state.status, AddByInviteCodeStatus.failure);
      expect(cubit.state.errorMessage, S().inviteCodeInvalid);
    });

    test('other failures keep the server message', () async {
      final repo = _Repo()..answer = Left(Failure('offline', null, const {}));
      final cubit = _cubit(repo);

      await cubit.submit('UXEBKV4');

      expect(cubit.state.errorMessage, 'offline');
    });

    test('typing again clears the error', () async {
      final repo = _Repo()..answer = Left(Failure('x', 404, const {}));
      final cubit = _cubit(repo);
      await cubit.submit('ZZZZZZ');

      cubit.clearError();

      expect(cubit.state.errorMessage, isNull);
    });
  });

  test('a favorite added by code shows first and is never duplicated', () {
    final favorites = FavoritesCubit(
      GetFavoritesUseCase(_Repo()),
      RemoveFavoriteUseCase(_Repo()),
    );

    favorites.addFavorite(_barber);
    favorites.addFavorite(_barber);

    expect(favorites.state.favorites, [_barber]);
  });

  group('the screen', () {
    late _Repo repo;
    late FavoritesCubit favorites;

    Future<void> pump(WidgetTester tester) async {
      repo = _Repo();
      favorites = FavoritesCubit(
        GetFavoritesUseCase(repo),
        RemoveFavoriteUseCase(repo),
      );
      final original = FlutterError.onError;
      FlutterError.onError = (details) {
        if (details.exception.toString().contains('overflowed')) return;
        original?.call(details);
      };
      addTearDown(() => FlutterError.onError = original);
      await sl.reset();
      SharedPreferences.setMockInitialValues({});
      sl.registerSingleton<PreferencesStorage>(
        PreferencesStorage(await SharedPreferences.getInstance()),
      );
      sl.registerSingleton<SecureStorage>(
        InMemorySecureStorage({SecureStorageKeys.userToken: 'token'}),
      );
      tester.view.physicalSize = const Size(1200, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () => context.push('/code'),
                child: const Text('open'),
              ),
            ),
          ),
          GoRoute(
            path: '/code',
            builder: (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider<FavoritesCubit>.value(value: favorites),
                BlocProvider(create: (_) => _cubit(repo)),
              ],
              child: const EnterInviteCodeScreen(),
            ),
          ),
          GoRoute(
            path: Routes.customerShopDetailScreen,
            builder: (_, state) => Scaffold(body: Text('shop ${state.extra}')),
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

    testWidgets('typing lowercase shows an uppercase code', (tester) async {
      await pump(tester);

      await tester.enterText(find.byType(TextField), 'uxebkv4');
      await tester.pump();

      expect(find.text('UXEBKV4'), findsOneWidget);
    });

    testWidgets('a pasted link becomes just the code', (tester) async {
      await pump(tester);

      await tester.enterText(
        find.byType(TextField),
        'https://gobeeeg.com/i/uxebkv4',
      );
      await tester.pump();

      expect(find.text('UXEBKV4'), findsOneWidget);
    });

    testWidgets('a short code shows the incomplete message under the field', (
      tester,
    ) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField), 'AB');

      await tester.tap(find.text(S().addToFavorites));
      await tester.pumpAndSettle();

      expect(find.text(S().inviteCodeTooShort), findsOneWidget);
      expect(repo.sentCodes, isEmpty);
    });

    testWidgets('a wrong code is explained and can be fixed', (tester) async {
      await pump(tester);
      repo.answer = Left(Failure('رابط الدعوة غير موجود', 404, const {}));
      await tester.enterText(find.byType(TextField), 'ZZZZZZ');

      await tester.tap(find.text(S().addToFavorites));
      await tester.pumpAndSettle();

      expect(find.text(S().inviteCodeInvalid), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'ZZZZZZ1');
      await tester.pump();

      expect(find.text(S().inviteCodeInvalid), findsNothing);
    });

    testWidgets('a good code adds the barber and shows it right away', (
      tester,
    ) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField), 'UXEBKV4');

      await tester.tap(find.text(S().addToFavorites));
      await tester.pump(const Duration(milliseconds: 300));

      expect(repo.sentCodes, ['UXEBKV4']);
      expect(favorites.state.favorites, [_barber]);
      expect(find.text(S().inviteAddedTitle('حلاق تجربة')), findsOneWidget);
      expect(find.text('صالون التجربة'), findsOneWidget);
    });

    testWidgets('view the salon opens it, done goes back', (tester) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField), 'UXEBKV4');
      await tester.tap(find.text(S().addToFavorites));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text(S().viewShopAction));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('shop 30'), findsOneWidget);
    });
  });
}
