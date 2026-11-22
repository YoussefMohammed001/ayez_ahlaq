import '../../domain/entities/shop_loyalty.dart';
import 'loyalty_card_model.dart';

class ShopLoyaltyModel extends ShopLoyalty {
  const ShopLoyaltyModel({
    required super.shopId,
    required super.shopName,
    required super.enabled,
    required super.visitsRequired,
    required super.endDate,
    required super.message,
    required super.cards,
  });

  factory ShopLoyaltyModel.fromJson(Map<String, dynamic> json) {
    final cards = json['barbers'] as List? ?? const [];

    return ShopLoyaltyModel(
      shopId: (json['shopId'] as num?)?.toInt() ?? 0,
      shopName: json['shopName'] as String? ?? '',
      enabled: json['enabled'] as bool? ?? false,
      visitsRequired: (json['visitsRequired'] as num?)?.toInt() ?? 0,
      endDate: DateTime.tryParse(json['endDate'] as String? ?? ''),
      message: json['message'] as String? ?? '',
      cards: cards
          .map(
            (card) => LoyaltyCardModel.fromJson(card as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
