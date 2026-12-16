import '../../domain/entities/customer_booking.dart';

class SameDayBookingChecker {
  const SameDayBookingChecker._();

  static bool hasConflict(List<CustomerBooking> bookings, String date) {
    return bookings.any(
      (booking) => !booking.status.isPast && booking.bookingDate == date,
    );
  }

  static CustomerBooking? bookedSlot(
    List<CustomerBooking> bookings, {
    required int shopId,
    required String date,
    required String slotTime,
  }) {
    for (final booking in bookings) {
      if (!booking.status.isPast &&
          booking.shopId == shopId &&
          booking.bookingDate == date &&
          _minutes(booking.slotTime) == _minutes(slotTime)) {
        return booking;
      }
    }
    return null;
  }

  static String _minutes(String time) =>
      time.length >= 5 ? time.substring(0, 5) : time;
}
