import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../entities/shop_loyalty.dart';
import '../repos/i_loyalty_repo.dart';

class GetShopLoyaltyUseCase {
  final ILoyaltyRepo _repo;

  GetShopLoyaltyUseCase(this._repo);

  Future<Either<Failure, ShopLoyalty>> call(int shopId) =>
      _repo.getShop(shopId);
}
