import 'package:ayez_ahlaq/core/di/sl.dart';
import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/entities/loyalty_card.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/entities/shop_loyalty.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/repos/i_loyalty_repo.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/use_cases/get_shop_loyalty_use_case.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/manager/shop_loyalty_cubit.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/widgets/booking_loyalty_reward_tile.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/widgets/shop_loyalty_section.dart';
import 'package:ayez_ahlaq/features/customer/shops/data/models/shop_model.dart';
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
  int? rewardServiceTypeId,
  String? rewardServiceName,
}) => LoyaltyCard(
  shopId: 3,
  shopName: "Men's Club",
  barberId: barberId,
  barberName: name,
  programActive: true,
  visitsRequired: 4,
  completedCount: done,
  remaining: 4 - done,
  rewardAvailable: reward,
  rewardsUsed: 0,
  message: '',
  rewardServiceTypeId: rewardServiceTypeId,
  rewardServiceName: rewardServiceName,
);

class _FakeRepo implements ILoyaltyRepo {
  Either<Failure, ShopLoyalty> shop;

  _FakeRepo(this.shop);

  @override
  Future<Either<Failure, List<LoyaltyCard>>> getCards() =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, ShopLoyalty>> getShop(int shopId) async => shop;
}

Future<void> _pump(
  WidgetTester tester,
  Either<Failure, ShopLoyalty> answer, {
  Widget body = const ShopLoyaltySection(shopId: 3, visitsRequired: 4),
  bool provide = false,
}) async {
  await sl.reset();
  sl.registerFactory(
    () => ShopLoyaltyCubit(GetShopLoyaltyUseCase(_FakeRepo(answer))),
  );
  await S.load(const Locale('ar'));
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) => MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: provide
              ? BlocProvider(
                  create: (_) => sl<ShopLoyaltyCubit>()..load(3),
                  child: body,
                )
              : body,
        ),
      ),
    ),
  );
  await tester.pump();
}

ShopLoyalty _shop(List<LoyaltyCard> cards) => ShopLoyalty(
  shopId: 3,
  shopName: "Men's Club",
  enabled: true,
  visitsRequired: 4,
  endDate: DateTime(2026, 12, 13),
  message: '',
  cards: cards,
);

void main() {
  test('a shop from the server knows its loyalty program', () {
    final shop = ShopModel.fromJson({
      'id': 3,
      'name': "Men's Club",
      'rating': 4.0,
      'reviewCount': 2,
      'loyaltyEnabled': true,
      'loyaltyVisitsRequired': 4,
    });

    expect(shop.loyaltyEnabled, isTrue);
    expect(shop.loyaltyVisitsRequired, 4);
  });

  test('a shop without the fields has no program', () {
    final shop = ShopModel.fromJson({'id': 3, 'name': 'x'});

    expect(shop.loyaltyEnabled, isFalse);
    expect(shop.loyaltyVisitsRequired, isNull);
  });

  test('only barbers the customer has started with are listed', () {
    final started = ShopLoyaltySection.started([
      _card(5, 'A'),
      _card(13, 'karam', done: 1),
      _card(14, 'B', done: 4, reward: true),
    ]);

    expect(started.map((c) => c.barberId), [13, 14]);
  });

  testWidgets('shows the rule and the progress with the barbers started', (
    tester,
  ) async {
    await _pump(
      tester,
      Right(_shop([_card(5, 'A'), _card(13, 'karam', done: 1)])),
    );

    expect(find.text(S().loyaltyProgramTitle), findsOneWidget);
    expect(find.text(S().loyaltyShopRule(4)), findsOneWidget);
    expect(
      find.text(S().loyaltyProgressRowLabel('karam', '1', '4')),
      findsOneWidget,
    );
    expect(find.textContaining('A:'), findsNothing);
  });

  testWidgets('says the next haircut is free for a barber with a reward', (
    tester,
  ) async {
    await _pump(
      tester,
      Right(
        _shop([
          _card(
            13,
            'karam',
            done: 4,
            reward: true,
            rewardServiceTypeId: 1,
            rewardServiceName: 'قصة',
          ),
        ]),
      ),
    );

    expect(
      find.text('karam: ${S().loyaltyBarberFreeFor('قصة')}'),
      findsOneWidget,
    );
  });

  testWidgets('still shows the rule when the progress cannot be loaded', (
    tester,
  ) async {
    await _pump(tester, Left(Failure('offline', null, const {})));

    expect(find.text(S().loyaltyShopRule(4)), findsOneWidget);
    expect(find.textContaining('karam'), findsNothing);
  });

  group('the booking reward tile', () {
    Widget tile(int barberId, int serviceTypeId, {bool use = true}) =>
        BookingLoyaltyRewardTile(
          barberId: barberId,
          serviceTypeId: serviceTypeId,
          useReward: use,
          onChanged: (_) {},
        );

    testWidgets('offers the free haircut for the rewarded service', (
      tester,
    ) async {
      await _pump(
        tester,
        Right(
          _shop([
            _card(
              13,
              'karam',
              done: 4,
              reward: true,
              rewardServiceTypeId: 1,
              rewardServiceName: 'قصة',
            ),
          ]),
        ),
        body: tile(13, 1),
        provide: true,
      );

      expect(find.text(S().loyaltyUseRewardTitle), findsOneWidget);
      expect(find.text(S().loyaltyUseRewardOn('قصة', 'karam')), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
    });

    testWidgets('says the reward is saved while the switch is off', (
      tester,
    ) async {
      await _pump(
        tester,
        Right(
          _shop([
            _card(
              13,
              'karam',
              done: 4,
              reward: true,
              rewardServiceTypeId: 1,
              rewardServiceName: 'قصة',
            ),
          ]),
        ),
        body: tile(13, 1, use: false),
        provide: true,
      );

      expect(find.text(S().loyaltyUseRewardOff), findsOneWidget);
    });

    testWidgets('only explains the restriction for another service', (
      tester,
    ) async {
      await _pump(
        tester,
        Right(
          _shop([
            _card(
              13,
              'karam',
              done: 4,
              reward: true,
              rewardServiceTypeId: 1,
              rewardServiceName: 'قصة',
            ),
          ]),
        ),
        body: tile(13, 3),
        provide: true,
      );

      expect(
        find.text(S().loyaltyRewardOtherService('karam', 'قصة')),
        findsOneWidget,
      );
      expect(find.byType(Switch), findsNothing);
    });

    testWidgets('stays hidden for a barber without a reward', (tester) async {
      await _pump(
        tester,
        Right(
          _shop([
            _card(13, 'karam', done: 4, reward: true, rewardServiceTypeId: 1),
            _card(5, 'Men', done: 1),
          ]),
        ),
        body: tile(5, 1),
        provide: true,
      );

      expect(find.byType(Switch), findsNothing);
      expect(find.text(S().loyaltyUseRewardTitle), findsNothing);
    });

    testWidgets('stays hidden while the reward is pending', (tester) async {
      final pending = LoyaltyCard(
        shopId: 3,
        shopName: "Men's Club",
        barberId: 13,
        barberName: 'karam',
        programActive: true,
        visitsRequired: 4,
        completedCount: 0,
        remaining: 4,
        rewardAvailable: false,
        rewardsUsed: 0,
        message: '',
        rewardPending: true,
      );
      await _pump(
        tester,
        Right(_shop([pending])),
        body: tile(13, 1),
        provide: true,
      );

      expect(find.byType(Switch), findsNothing);
    });

    testWidgets('stays hidden when the progress cannot be loaded', (
      tester,
    ) async {
      await _pump(
        tester,
        Left(Failure('offline', null, const {})),
        body: tile(13, 1),
        provide: true,
      );

      expect(find.byType(Switch), findsNothing);
    });
  });
}
