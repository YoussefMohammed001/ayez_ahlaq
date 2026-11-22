import '../../../booking/domain/entities/customer_booking.dart';
import '../../../booking/presentation/manager/my_bookings_cubit.dart';
import '../../domain/services/loyalty_refresh_source.dart';

class BookingLoyaltyRefresh implements LoyaltyRefreshSource {
  final MyBookingsCubit _bookings;

  BookingLoyaltyRefresh(this._bookings);

  @override
  Stream<void> get changes => _bookings.stream
      .map((state) => _signature(state.bookings))
      .distinct()
      .skip(1);

  static String _signature(List<CustomerBooking> bookings) => bookings
      .map((booking) => '${booking.id}:${booking.status.name}')
      .join(',');
}
