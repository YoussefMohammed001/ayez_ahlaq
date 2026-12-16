import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../../domain/entities/loyalty_card.dart';
import '../../domain/entities/shop_loyalty.dart';
import '../../domain/repos/i_loyalty_repo.dart';
import '../apis/customer_loyalty_api.dart';
import '../models/loyalty_card_model.dart';
import '../models/shop_loyalty_model.dart';
import '../../../../../core/error/safe_either.dart';

class LoyaltyRepo implements ILoyaltyRepo {
  final CustomerLoyaltyApi _api;

  LoyaltyRepo(this._api);

  @override
  Future<Either<Failure, List<LoyaltyCard>>> getCards() async {
    final result = await _api.getCards();
    return result.mapSafe((response) {
      final data = response['data'] as List? ?? const [];
      return data
          .map(
            (json) => LoyaltyCardModel.fromJson(json as Map<String, dynamic>),
          )
          .toList();
    });
  }

  @override
  Future<Either<Failure, ShopLoyalty>> getShop(int shopId) async {
    final result = await _api.getShop(shopId);
    return result.mapSafe(
      (response) =>
          ShopLoyaltyModel.fromJson(response['data'] as Map<String, dynamic>),
    );
  }
}
