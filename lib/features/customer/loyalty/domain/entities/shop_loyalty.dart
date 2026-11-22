import 'package:equatable/equatable.dart';
import 'loyalty_card.dart';

class ShopLoyalty extends Equatable {
  final int shopId;
  final String shopName;
  final bool enabled;
  final int visitsRequired;
  final DateTime? endDate;
  final String message;
  final List<LoyaltyCard> cards;

  const ShopLoyalty({
    required this.shopId,
    required this.shopName,
    required this.enabled,
    required this.visitsRequired,
    required this.endDate,
    required this.message,
    required this.cards,
  });

  @override
  List<Object?> get props => [
    shopId,
    shopName,
    enabled,
    visitsRequired,
    endDate,
    message,
    cards,
  ];
}
