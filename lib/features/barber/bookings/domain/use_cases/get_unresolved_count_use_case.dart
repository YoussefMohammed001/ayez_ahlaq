import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../repos/i_barber_booking_repo.dart';

class GetUnresolvedCountUseCase {
  final IBarberBookingRepo _repo;

  GetUnresolvedCountUseCase(this._repo);

  Future<Either<Failure, int>> call() async {
    final result = await _repo.getUnresolvedBookings(page: 0, size: 1);
    return result.map((page) => page.totalElements);
  }
}
