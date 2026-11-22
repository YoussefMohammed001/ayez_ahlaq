import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../entities/barber_loyalty_status.dart';
import '../repos/i_barber_loyalty_repo.dart';

class GetBarberLoyaltyUseCase {
  final IBarberLoyaltyRepo _repo;

  GetBarberLoyaltyUseCase(this._repo);

  Future<Either<Failure, BarberLoyaltyStatus>> call() => _repo.getStatus();
}
