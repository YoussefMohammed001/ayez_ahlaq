import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../entities/customer_booking.dart';
import '../repos/i_customer_booking_repo.dart';

class RescheduleBookingUseCase {
  final ICustomerBookingRepo _repo;

  RescheduleBookingUseCase(this._repo);

  Future<Either<Failure, (CustomerBooking, String)>> call({
    required int bookingId,
    required String date,
    required String slotTime,
  }) => _repo.rescheduleBooking(
    bookingId: bookingId,
    date: date,
    slotTime: slotTime,
  );
}
