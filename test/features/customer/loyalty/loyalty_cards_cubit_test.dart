import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/entities/loyalty_card.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/entities/shop_loyalty.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/repos/i_loyalty_repo.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/services/loyalty_refresh_source.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/use_cases/get_loyalty_cards_use_case.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/manager/loyalty_cards_cubit.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/manager/loyalty_cards_state.dart';
import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

const _card = LoyaltyCard(
  shopId: 3,
  shopName: "Men's Club",
  barberId: 13,
  barberName: 'karam',
  programActive: true,
  visitsRequired: 4,
  completedCount: 1,
  remaining: 3,
  rewardAvailable: false,
  rewardsUsed: 0,
  message: '',
);

class _FakeRepo implements ILoyaltyRepo {
  Either<Failure, List<LoyaltyCard>> cards = const Right([_card]);

  @override
  Future<Either<Failure, List<LoyaltyCard>>> getCards() async => cards;

  @override
  Future<Either<Failure, ShopLoyalty>> getShop(int shopId) =>
      throw UnimplementedError();
}

class _ManualRefresh implements LoyaltyRefreshSource {
  final controller = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => controller.stream;
}

void main() {
  test('loading brings the cards', () async {
    final cubit = LoyaltyCardsCubit(GetLoyaltyCardsUseCase(_FakeRepo()));

    await cubit.load();

    expect(cubit.state.status, LoyaltyCardsStatus.success);
    expect(cubit.state.cards, [_card]);
  });

  test('a failure keeps the message and no cards', () async {
    final repo = _FakeRepo()..cards = Left(Failure('offline', null, const {}));
    final cubit = LoyaltyCardsCubit(GetLoyaltyCardsUseCase(repo));

    await cubit.load();

    expect(cubit.state.status, LoyaltyCardsStatus.failure);
    expect(cubit.state.errorMessage, 'offline');
    expect(cubit.state.cards, isEmpty);
  });

  test(
    'a refresh after a failure replaces the old state with the cards',
    () async {
      final repo = _FakeRepo()
        ..cards = Left(Failure('offline', null, const {}));
      final cubit = LoyaltyCardsCubit(GetLoyaltyCardsUseCase(repo));
      await cubit.load();

      repo.cards = const Right([_card]);
      await cubit.load();

      expect(cubit.state.status, LoyaltyCardsStatus.success);
      expect(cubit.state.errorMessage, isNull);
    },
  );

  test(
    'a booking change refreshes the cards without a loading state',
    () async {
      final repo = _FakeRepo();
      final refresh = _ManualRefresh();
      final cubit = LoyaltyCardsCubit(GetLoyaltyCardsUseCase(repo), refresh);
      await cubit.load();
      final states = <LoyaltyCardsStatus>[];
      cubit.stream.listen((state) => states.add(state.status));

      const pending = LoyaltyCard(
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
      repo.cards = const Right([pending]);
      refresh.controller.add(null);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.cards.single.rewardPending, isTrue);
      expect(states, isNot(contains(LoyaltyCardsStatus.loading)));
    },
  );

  test('a failed silent refresh keeps the cards on screen', () async {
    final repo = _FakeRepo();
    final refresh = _ManualRefresh();
    final cubit = LoyaltyCardsCubit(GetLoyaltyCardsUseCase(repo), refresh);
    await cubit.load();

    repo.cards = Left(Failure('offline', null, const {}));
    refresh.controller.add(null);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.status, LoyaltyCardsStatus.success);
    expect(cubit.state.cards, [_card]);
  });
}
