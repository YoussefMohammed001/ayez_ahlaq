import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../../../../../core/network/constants/endpoints.dart';
import '../../../../../core/network/dio/network_service.dart';

class CustomerLoyaltyApi {
  final NetworkService _networkService;

  CustomerLoyaltyApi(this._networkService);

  Future<Either<Failure, dynamic>> getCards() {
    return _networkService.getData(endPoint: EndPoints.customerLoyalty);
  }

  Future<Either<Failure, dynamic>> getShop(int shopId) {
    return _networkService.getData(
      endPoint: EndPoints.customerLoyaltyShop(shopId),
    );
  }
}
