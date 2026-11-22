import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../../../../../core/network/constants/endpoints.dart';
import '../../../../../core/network/dio/network_service.dart';

class BarberLoyaltyApi {
  final NetworkService _networkService;

  BarberLoyaltyApi(this._networkService);

  Future<Either<Failure, dynamic>> getStatus() {
    return _networkService.getData(endPoint: EndPoints.barberLoyalty);
  }
}
