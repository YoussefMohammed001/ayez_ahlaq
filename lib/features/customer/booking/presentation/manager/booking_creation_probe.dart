import 'dart:async';
import '../../domain/entities/customer_booking.dart';
import '../../domain/use_cases/get_bookings_use_case.dart';
import 'same_day_booking_checker.dart';

class BookingCreationProbe {
  static const _timeout = Duration(seconds: 5);

  final GetBookingsUseCase _getBookings;

  const BookingCreationProbe(this._getBookings);

  Future<bool> hasSameDayBooking(String date) async {
    final bookings = await _fetch();
    return bookings != null &&
        SameDayBookingChecker.hasConflict(bookings, date);
  }

  Future<CustomerBooking?> findCreated({
    required int shopId,
    required String date,
    required String slotTime,
  }) async {
    final bookings = await _fetch();
    if (bookings == null) return null;
    return SameDayBookingChecker.bookedSlot(
      bookings,
      shopId: shopId,
      date: date,
      slotTime: slotTime,
    );
  }

  Future<List<CustomerBooking>?> _fetch() async {
    try {
      final result = await _getBookings().timeout(_timeout);
      return result.fold((_) => null, (bookings) => bookings);
    } on TimeoutException {
      return null;
    }
  }
}
