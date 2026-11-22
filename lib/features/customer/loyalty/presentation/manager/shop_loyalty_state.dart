import 'package:equatable/equatable.dart';
import '../../domain/entities/loyalty_card.dart';
import '../../domain/entities/shop_loyalty.dart';

enum ShopLoyaltyStatus { initial, loading, success, failure }

class ShopLoyaltyState extends Equatable {
  final ShopLoyaltyStatus status;
  final ShopLoyalty? loyalty;

  const ShopLoyaltyState({
    this.status = ShopLoyaltyStatus.initial,
    this.loyalty,
  });

  LoyaltyCard? cardOf(int? barberId) {
    if (barberId == null) return null;
    for (final card in loyalty?.cards ?? const <LoyaltyCard>[]) {
      if (card.barberId == barberId && card.programActive) return card;
    }
    return null;
  }

  LoyaltyCard? rewardCardFor(int? barberId) {
    final card = cardOf(barberId);
    return card != null && card.rewardReady ? card : null;
  }

  List<String> rewardBarbersFor(int serviceTypeId) => [
    for (final card in loyalty?.cards ?? const <LoyaltyCard>[])
      if (card.programActive && card.rewardCovers(serviceTypeId))
        card.barberName,
  ];

  @override
  List<Object?> get props => [status, loyalty];
}
