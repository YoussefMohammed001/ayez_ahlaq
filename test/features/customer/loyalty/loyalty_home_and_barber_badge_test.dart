import 'package:ayez_ahlaq/core/di/sl.dart';
import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/session/session_scope.dart';
import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/entities/loyalty_card.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/entities/shop_loyalty.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/repos/i_loyalty_repo.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/use_cases/get_loyalty_cards_use_case.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/use_cases/get_shop_loyalty_use_case.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/manager/loyalty_cards_cubit.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/manager/shop_loyalty_cubit.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/widgets/barber_loyalty_badge.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/widgets/loyalty_card_tile.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/widgets/loyalty_home_section.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

LoyaltyCard _card(
  int barberId,
  String name, {
  int done = 0,
  bool reward = false,
  bool active = true,
}) => LoyaltyCard(
  shopId: 3,
  shopName: "Men's Club",
  barberId: barberId,
  barberName: name,
  programActive: active,
  visitsRequired: 4,
  completedCount: done,
  remaining: 4 - done,
  rewardAvailable: reward,
  rewardsUsed: 0,
  message: '',
);

class _FakeRepo implements ILoyaltyRepo {
  List<LoyaltyCard> cards;

  _FakeRepo(this.cards);

  @override
  Future<Either<Failure, List<LoyaltyCard>>> getCards() async => Right(cards);

  @override
  Future<Either<Failure, ShopLoyalty>> getShop(int shopId) async => Right(
    ShopLoyalty(
      shopId: shopId,
      shopName: "Men's Club",
      enabled: true,
      visitsRequired: 4,
      endDate: null,
      message: '',
      cards: cards,
    ),
  );
}

Future<void> _pump(WidgetTester tester, Widget body) async {
  await S.load(const Locale('ar'));
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) => MaterialApp(
        theme: lightTheme,
        home: Scaffold(body: SingleChildScrollView(child: body)),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _pumpHome(WidgetTester tester, List<LoyaltyCard> cards) async {
  await sl.reset();
  SessionScope.reset();
  addTearDown(SessionScope.reset);
  sl.registerFactory(
    () => LoyaltyCardsCubit(GetLoyaltyCardsUseCase(_FakeRepo(cards))),
  );
  await _pump(tester, const LoyaltyHomeSection());
}

Future<void> _pumpBadge(
  WidgetTester tester,
  List<LoyaltyCard> cards,
  int barberId,
) async {
  await sl.reset();
  final cubit = ShopLoyaltyCubit(GetShopLoyaltyUseCase(_FakeRepo(cards)));
  await cubit.load(3);
  await _pump(
    tester,
    BlocProvider.value(
      value: cubit,
      child: BarberLoyaltyBadge(barberId: barberId),
    ),
  );
}

void main() {
  group('the cards shown on the home', () {
    test('a ready reward comes first', () {
      final shown = LoyaltyHomeSection.shown([
        _card(1, 'A', done: 1),
        _card(2, 'B', done: 2),
        _card(3, 'C', done: 4, reward: true),
      ]);

      expect(shown.map((c) => c.barberName), ['C', 'A', 'B']);
    });

    test('only the first few cards are kept for the strip', () {
      final shown = LoyaltyHomeSection.shown([
        for (var i = 0; i < 9; i++) _card(i, 'B$i', done: 1),
      ]);

      expect(shown, hasLength(LoyaltyHomeSection.maxCards));
    });

    test('a program that ended is left out', () {
      final shown = LoyaltyHomeSection.shown([
        _card(1, 'A', done: 2, active: false),
      ]);

      expect(shown, isEmpty);
    });

    testWidgets('shows the same card as the loyalty screen', (tester) async {
      await _pumpHome(tester, [_card(13, 'karam', done: 1)]);

      expect(find.text(S().loyaltyCardsTitle), findsOneWidget);
      expect(find.byType(LoyaltyCardTile), findsOneWidget);
      expect(find.text(S().loyaltyCardBarberLine('karam')), findsOneWidget);
    });

    testWidgets('scrolls sideways when there are several cards', (
      tester,
    ) async {
      await _pumpHome(tester, [
        _card(13, 'karam', done: 1),
        _card(8, 'Karim', done: 2),
      ]);

      final strip = tester.widget<ListView>(find.byType(ListView).last);

      expect(strip.scrollDirection, Axis.horizontal);
      expect(find.byType(LoyaltyCardTile), findsWidgets);
    });

    testWidgets(
      'the strip reaches both edges of the screen, not the page margin',
      (tester) async {
        await sl.reset();
        SessionScope.reset();
        addTearDown(SessionScope.reset);
        sl.registerFactory(
          () => LoyaltyCardsCubit(
            GetLoyaltyCardsUseCase(
              _FakeRepo([
                _card(13, 'karam', done: 1),
                _card(8, 'Karim', done: 2),
              ]),
            ),
          ),
        );
        await _pump(
          tester,
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: LoyaltyHomeSection(),
          ),
        );

        final strip = tester.getRect(find.byType(ListView).last);

        expect(strip.left, 0);
        expect(strip.right, tester.view.physicalSize.width);
      },
    );

    testWidgets('shows nothing when the customer has no cards', (tester) async {
      await _pumpHome(tester, const []);

      expect(find.text(S().loyaltyCardsTitle), findsNothing);
      expect(find.byType(LoyaltyCardTile), findsNothing);
    });
  });

  group('the badge on a barber while choosing', () {
    testWidgets('says the haircut is free when the reward is ready', (
      tester,
    ) async {
      await _pumpBadge(tester, [_card(13, 'karam', done: 4, reward: true)], 13);

      expect(find.text(S().loyaltyBarberFree), findsOneWidget);
    });

    testWidgets('shows the progress for a barber the customer started with', (
      tester,
    ) async {
      await _pumpBadge(tester, [_card(13, 'karam', done: 2)], 13);

      expect(find.text(S().loyaltyBarberProgress('2', '4')), findsOneWidget);
    });

    testWidgets('shows nothing for another barber', (tester) async {
      await _pumpBadge(tester, [_card(13, 'karam', done: 4, reward: true)], 8);

      expect(find.text(S().loyaltyBarberFree), findsNothing);
    });

    testWidgets('shows nothing for a barber with no visits yet', (
      tester,
    ) async {
      await _pumpBadge(tester, [_card(8, 'Karim')], 8);

      expect(find.byIcon(Icons.card_giftcard_rounded), findsNothing);
    });
  });
}
