import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../../domain/entities/barber_loyalty_status.dart';
import '../../domain/repos/i_barber_loyalty_repo.dart';
import '../apis/barber_loyalty_api.dart';
import '../models/barber_loyalty_status_model.dart';
import '../../../../../core/error/safe_either.dart';

class BarberLoyaltyRepo implements IBarberLoyaltyRepo {
  final BarberLoyaltyApi _api;

  BarberLoyaltyRepo(this._api);

  @override
  Future<Either<Failure, BarberLoyaltyStatus>> getStatus() async {
    final result = await _api.getStatus();
    return result.mapSafe(
      (response) => BarberLoyaltyStatusModel.fromJson(
        response['data'] as Map<String, dynamic>,
      ),
    );
  }
}
