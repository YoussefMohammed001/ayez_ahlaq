import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../entities/barber_loyalty_status.dart';

abstract class IBarberLoyaltyRepo {
  Future<Either<Failure, BarberLoyaltyStatus>> getStatus();
}
