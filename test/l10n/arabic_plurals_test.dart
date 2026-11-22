import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => S.load(const Locale('ar')));

  group('settling bookings message', () {
    String message(int count) => S().unresolvedNudgeMessage(count);

    test('one booking is singular', () {
      expect(message(1), startsWith('لديك حجز واحد'));
    });

    test('two bookings use the dual', () {
      expect(message(2), startsWith('لديك حجزين'));
    });

    test('three to ten use the broken plural', () {
      for (final count in [3, 5, 7, 10]) {
        expect(
          message(count),
          startsWith('لديك $count حجوزات'),
          reason: '$count',
        );
      }
    });

    test('eleven and above use the singular noun after the number', () {
      for (final count in [11, 12, 40, 99, 100, 250]) {
        expect(
          message(count),
          startsWith('لديك $count حجز '),
          reason: '$count',
        );
      }
    });
  });

  group('other counted nouns', () {
    test('reviews', () {
      expect(S().reviewsCount(1), 'تقييم واحد');
      expect(S().reviewsCount(2), 'تقييمين');
      expect(S().reviewsCount(7), '7 تقييمات');
      expect(S().reviewsCount(12), '12 تقييم');
    });

    test('orders', () {
      expect(S().customerOrderCount(1), 'طلب واحد');
      expect(S().customerOrderCount(2), 'طلبين');
      expect(S().customerOrderCount(5), '5 طلبات');
      expect(S().customerOrderCount(40), '40 طلب');
    });

    test('days left', () {
      expect(S().barberLoyaltyDaysLeftValue(1), 'يوم واحد');
      expect(S().barberLoyaltyDaysLeftValue(2), 'يومين');
      expect(S().barberLoyaltyDaysLeftValue(9), '9 أيام');
      expect(S().barberLoyaltyDaysLeftValue(30), '30 يوم');
    });

    test('haircuts left on a loyalty card', () {
      expect(
        S().loyaltyCardRemaining(1),
        'باقي حلاقة واحدة لتحصل على حلاقة مجانية',
      );
      expect(
        S().loyaltyCardRemaining(2),
        'باقي حلاقتين لتحصل على حلاقة مجانية',
      );
      expect(
        S().loyaltyCardRemaining(3),
        'باقي 3 حلاقات لتحصل على حلاقة مجانية',
      );
      expect(
        S().loyaltyCardRemaining(12),
        'باقي 12 حلاقة لتحصل على حلاقة مجانية',
      );
    });

    test('the loyalty rule', () {
      expect(S().loyaltyShopBadge(4), 'كل 4 حلاقات = حلاقة مجانية');
      expect(S().loyaltyShopBadge(1), 'كل حلاقة = حلاقة مجانية');
    });

    test('documents, orders and requests waiting', () {
      expect(S().missingDocumentsHomeCount(1), 'ينقصك مستند واحد مطلوب');
      expect(S().missingDocumentsHomeCount(2), 'ينقصك مستندين مطلوبين');
      expect(S().missingDocumentsHomeCount(4), 'ينقصك 4 مستندات مطلوبة');
      expect(S().newStorefrontOrdersCount(1), 'لديك طلب جديد واحد على متجرك');
      expect(S().newStorefrontOrdersCount(7), 'لديك 7 طلبات جديدة على متجرك');
      expect(S().newStorefrontOrdersCount(15), 'لديك 15 طلب جديد على متجرك');
      expect(
        S().homeServicePendingCount(3),
        'لديك 3 طلبات حلاقة منزلية بانتظار الرد',
      );
    });

    test('units and salons', () {
      expect(S().stockUnits(1), 'قطعة واحدة');
      expect(S().stockUnits(2), 'قطعتين');
      expect(S().stockUnits(6), '6 قطع');
      expect(S().stockUnits(20), '20 قطعة');
      expect(S().shopsSelectedHint(2), 'سيظهر العرض لصالونين');
    });
  });
}
