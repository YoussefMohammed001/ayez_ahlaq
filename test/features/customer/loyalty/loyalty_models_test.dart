import 'package:ayez_ahlaq/features/customer/loyalty/data/models/loyalty_card_model.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/data/models/shop_loyalty_model.dart';
import 'package:flutter_test/flutter_test.dart';

const _cardJson = {
  'shopId': 3,
  'shopName': "Men's Club",
  'barberId': 13,
  'barberName': 'karam',
  'programActive': true,
  'visitsRequired': 4,
  'completedCount': 1,
  'remaining': 3,
  'rewardAvailable': false,
  'rewardsUsed': 0,
  'message': 'احلق 3 مرات أخرى عند karam لتحصل على حلاقة مجانية',
};

void main() {
  test('a card from the server keeps every field', () {
    final card = LoyaltyCardModel.fromJson(_cardJson);

    expect(card.shopId, 3);
    expect(card.barberId, 13);
    expect(card.barberName, 'karam');
    expect(card.visitsRequired, 4);
    expect(card.completedCount, 1);
    expect(card.remaining, 3);
    expect(card.rewardAvailable, isFalse);
    expect(card.message, contains('karam'));
  });

  test('a card with a reward knows the one service it covers', () {
    final card = LoyaltyCardModel.fromJson({
      ..._cardJson,
      'completedCount': 4,
      'remaining': 0,
      'rewardAvailable': true,
      'rewardServiceTypeId': 1,
      'rewardServiceName': 'قصة شعر عادية',
      'rewardPending': false,
    });

    expect(card.rewardReady, isTrue);
    expect(card.rewardServiceName, 'قصة شعر عادية');
    expect(card.rewardCovers(1), isTrue);
    expect(card.rewardCovers(3), isFalse);
    expect(card.rewardCovers(null), isFalse);
  });

  test('a pending reward is not ready and covers nothing', () {
    final card = LoyaltyCardModel.fromJson({
      ..._cardJson,
      'rewardAvailable': false,
      'rewardPending': true,
      'rewardServiceTypeId': null,
      'rewardServiceName': null,
    });

    expect(card.rewardPending, isTrue);
    expect(card.rewardReady, isFalse);
    expect(card.rewardCovers(1), isFalse);
  });

  test('a card with missing fields falls back to safe values', () {
    final card = LoyaltyCardModel.fromJson(const {});

    expect(card.programActive, isFalse);
    expect(card.visitsRequired, 0);
    expect(card.shopName, isEmpty);
    expect(card.rewardPending, isFalse);
    expect(card.rewardServiceTypeId, isNull);
  });

  test('the stamps never exceed the visits required', () {
    final card = LoyaltyCardModel.fromJson({..._cardJson, 'completedCount': 6});

    expect(card.stampsShown, 4);
  });

  test('a shop answer carries the program and a card per barber', () {
    final shop = ShopLoyaltyModel.fromJson({
      'shopId': 3,
      'shopName': "Men's Club",
      'enabled': true,
      'visitsRequired': 4,
      'endDate': '2026-12-13',
      'message': 'كل 4 حلاقات عند نفس الحلاق، الحلاقة التالية مجانية بالكامل',
      'barbers': [
        _cardJson,
        {..._cardJson, 'barberId': 5, 'completedCount': 0, 'remaining': 4},
      ],
    });

    expect(shop.enabled, isTrue);
    expect(shop.endDate, DateTime(2026, 12, 13));
    expect(shop.cards.map((c) => c.barberId), [13, 5]);
  });

  test('a shop answer without barbers or a date still parses', () {
    final shop = ShopLoyaltyModel.fromJson({'shopId': 3, 'enabled': false});

    expect(shop.cards, isEmpty);
    expect(shop.endDate, isNull);
  });
}
