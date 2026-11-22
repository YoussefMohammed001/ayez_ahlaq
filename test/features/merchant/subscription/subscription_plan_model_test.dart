import 'package:ayez_ahlaq/features/merchant/subscription/data/models/subscription_plan_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a plan that includes attendance says so', () {
    final plan = SubscriptionPlanModel.fromJson({
      'id': 11,
      'name': 'zz-submerchant-test-plan',
      'price': 0,
      'attendanceEnabled': true,
    });

    expect(plan.attendanceEnabled, isTrue);
  });

  test('a plan without the field does not include attendance', () {
    final plan = SubscriptionPlanModel.fromJson({
      'id': 7,
      'name': 'VIP',
      'price': 1500,
    });

    expect(plan.attendanceEnabled, isFalse);
  });

  test('a plan with attendance off does not include it', () {
    final plan = SubscriptionPlanModel.fromJson({
      'id': 7,
      'name': 'VIP',
      'price': 1500,
      'attendanceEnabled': false,
    });

    expect(plan.attendanceEnabled, isFalse);
  });
}
