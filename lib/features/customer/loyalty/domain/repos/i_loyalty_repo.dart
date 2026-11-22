import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../entities/loyalty_card.dart';
import '../entities/shop_loyalty.dart';

abstract class ILoyaltyRepo {
  Future<Either<Failure, List<LoyaltyCard>>> getCards();

  Future<Either<Failure, ShopLoyalty>> getShop(int shopId);
}
