import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/entities/loyalty_card.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/widgets/loyalty_card_tile.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

LoyaltyCard _card({
  int completed = 1,
  int remaining = 3,
  bool reward = false,
  bool active = true,
  int used = 0,
}) => LoyaltyCard(
  shopId: 3,
  shopName: "Men's Club",
  barberId: 13,
  barberName: 'karam',
  programActive: active,
  visitsRequired: 4,
  completedCount: completed,
  remaining: remaining,
  rewardAvailable: reward,
  rewardsUsed: used,
  message: '',
);

Future<void> _pump(WidgetTester tester, LoyaltyCard card) async {
  await S.load(const Locale('ar'));
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) => MaterialApp(
        theme: lightTheme,
        home: Scaffold(body: LoyaltyCardTile(card: card)),
      ),
    ),
  );
}

void main() {
  testWidgets('shows the shop, the barber and how many are left', (
    tester,
  ) async {
    await _pump(tester, _card());

    expect(find.text("Men's Club"), findsOneWidget);
    expect(find.text(S().loyaltyCardBarberLine('karam')), findsOneWidget);
    expect(find.text(S().loyaltyCardRemaining(3)), findsOneWidget);
  });

  testWidgets('says the next haircut is free once the stamps are complete', (
    tester,
  ) async {
    await _pump(tester, _card(completed: 4, remaining: 0, reward: true));

    expect(find.text(S().loyaltyCardRewardReady), findsOneWidget);
    expect(find.text(S().loyaltyCardRemaining(0)), findsNothing);
  });

  testWidgets('tells the program ended and hides the remaining count', (
    tester,
  ) async {
    await _pump(tester, _card(active: false));

    expect(find.text(S().loyaltyCardEnded), findsOneWidget);
    expect(find.text(S().loyaltyCardRemaining(3)), findsNothing);
  });

  testWidgets('mentions the free haircuts already used', (tester) async {
    await _pump(tester, _card(used: 2));

    expect(find.text(S().loyaltyCardRewardsUsed('2')), findsOneWidget);
  });

  testWidgets('draws one stamp per visit plus the gift', (tester) async {
    await _pump(tester, _card());

    expect(find.byIcon(Icons.content_cut_rounded), findsNWidgets(4));
    expect(find.byIcon(Icons.card_giftcard_rounded), findsOneWidget);
  });
}
