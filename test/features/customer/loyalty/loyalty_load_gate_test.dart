import 'dart:async';

import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/core/widgets/list_skeleton.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/entities/loyalty_card.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/entities/shop_loyalty.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/repos/i_loyalty_repo.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/use_cases/get_shop_loyalty_use_case.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/manager/shop_loyalty_cubit.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/widgets/loyalty_load_gate.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/widgets/service_loyalty_badge.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _ready = LoyaltyCard(
  shopId: 3,
  shopName: "Men's Club",
  barberId: 13,
  barberName: 'karam',
  programActive: true,
  visitsRequired: 4,
  completedCount: 4,
  remaining: 0,
  rewardAvailable: true,
  rewardsUsed: 0,
  message: '',
  rewardServiceTypeId: 1,
  rewardServiceName: 'قصة',
);

class _SlowRepo implements ILoyaltyRepo {
  final answer = Completer<Either<Failure, ShopLoyalty>>();

  @override
  Future<Either<Failure, List<LoyaltyCard>>> getCards() =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, ShopLoyalty>> getShop(int shopId) => answer.future;
}

ShopLoyalty _shop() => ShopLoyalty(
  shopId: 3,
  shopName: "Men's Club",
  enabled: true,
  visitsRequired: 4,
  endDate: DateTime(2026, 12, 13),
  message: '',
  cards: const [_ready],
);

Future<ShopLoyaltyCubit> _pump(
  WidgetTester tester,
  _SlowRepo repo, {
  bool enabled = true,
}) async {
  await S.load(const Locale('ar'));
  final cubit = ShopLoyaltyCubit(GetShopLoyaltyUseCase(repo))..load(3);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) => MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: LoyaltyLoadGate(
              enabled: enabled,
              builder: (_) => const Column(
                children: [
                  Text('barbers'),
                  ServiceLoyaltyBadge(serviceTypeId: 1),
                  ServiceLoyaltyBadge(serviceTypeId: 3),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return cubit;
}

void main() {
  testWidgets('nothing but a skeleton shows until the loyalty is loaded', (
    tester,
  ) async {
    final repo = _SlowRepo();
    await _pump(tester, repo);

    expect(find.byType(ListSkeleton), findsOneWidget);
    expect(find.text('barbers'), findsNothing);

    repo.answer.complete(Right(_shop()));
    await tester.pumpAndSettle();

    expect(find.byType(ListSkeleton), findsNothing);
    expect(find.text('barbers'), findsOneWidget);
  });

  testWidgets('the free barber is already there when the content shows', (
    tester,
  ) async {
    final repo = _SlowRepo();
    await _pump(tester, repo);

    repo.answer.complete(Right(_shop()));
    await tester.pumpAndSettle();

    expect(find.text(S().loyaltyServiceFreeWith('karam')), findsOneWidget);
  });

  testWidgets('a failed load still shows the content, without a badge', (
    tester,
  ) async {
    final repo = _SlowRepo();
    await _pump(tester, repo);

    repo.answer.complete(Left(Failure('offline', null, const {})));
    await tester.pumpAndSettle();

    expect(find.text('barbers'), findsOneWidget);
    expect(find.textContaining('karam'), findsNothing);
  });

  testWidgets('a shop without a loyalty program never waits', (tester) async {
    final repo = _SlowRepo();
    await _pump(tester, repo, enabled: false);

    expect(find.text('barbers'), findsOneWidget);
    expect(find.byType(ListSkeleton), findsNothing);
  });
}
