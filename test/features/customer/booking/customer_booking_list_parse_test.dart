import 'package:ayez_ahlaq/features/customer/booking/data/models/customer_booking_model.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> json(int id) => {
  'id': id,
  'status': 'PENDING',
  'serviceTypeId': 2,
  'canReschedule': true,
  'autoSelect': false,
};

void main() {
  test('a plain list is parsed', () {
    final bookings = CustomerBookingModel.listFrom([json(1), json(2)]);

    expect(bookings.map((b) => b.id), [1, 2]);
    expect(bookings.first.canReschedule, isTrue);
    expect(bookings.first.serviceTypeId, 2);
  });

  test('a paged response is parsed from its content', () {
    final bookings = CustomerBookingModel.listFrom({
      'content': [json(7)],
      'page': 0,
      'totalElements': 1,
    });

    expect(bookings.map((b) => b.id), [7]);
  });

  test('an empty or missing payload gives an empty list', () {
    expect(CustomerBookingModel.listFrom(null), isEmpty);
    expect(CustomerBookingModel.listFrom(<String, dynamic>{}), isEmpty);
  });
}
