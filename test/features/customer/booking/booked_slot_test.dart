import 'package:ayez_ahlaq/features/customer/booking/domain/entities/customer_booking.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/customer_booking_status.dart';
import 'package:ayez_ahlaq/features/customer/booking/presentation/manager/same_day_booking_checker.dart';
import 'package:flutter_test/flutter_test.dart';

CustomerBooking _booking({
  int shopId = 3,
  String date = '2026-12-19',
  String slot = '11:40:00',
  CustomerBookingStatus status = CustomerBookingStatus.pending,
}) => CustomerBooking(
  id: 1,
  code: 'BK-1',
  status: status,
  shopId: shopId,
  shopName: 'shop',
  barberId: 1,
  barberName: 'barber',
  serviceLabel: 'cut',
  totalPrice: 100,
  bookingDate: date,
  slotTime: slot,
  paymentMethod: 'CASH',
  ratedBarber: false,
  ratedShop: false,
);

void main() {
  test('finds the booking even when the server pads the seconds', () {
    final found = SameDayBookingChecker.bookedSlot(
      [_booking()],
      shopId: 3,
      date: '2026-12-19',
      slotTime: '11:40',
    );

    expect(found, isNotNull);
  });

  test('ignores another shop or another time', () {
    final bookings = [_booking(shopId: 9), _booking(slot: '12:10:00')];

    final found = SameDayBookingChecker.bookedSlot(
      bookings,
      shopId: 3,
      date: '2026-12-19',
      slotTime: '11:40',
    );

    expect(found, isNull);
  });
}
