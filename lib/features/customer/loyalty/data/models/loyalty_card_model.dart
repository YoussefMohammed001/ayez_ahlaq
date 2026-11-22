import '../../domain/entities/loyalty_card.dart';

class LoyaltyCardModel extends LoyaltyCard {
  const LoyaltyCardModel({
    required super.shopId,
    required super.shopName,
    required super.barberId,
    required super.barberName,
    required super.programActive,
    required super.visitsRequired,
    required super.completedCount,
    required super.remaining,
    required super.rewardAvailable,
    required super.rewardsUsed,
    required super.message,
    super.rewardServiceTypeId,
    super.rewardServiceName,
    super.rewardPending,
  });

  factory LoyaltyCardModel.fromJson(Map<String, dynamic> json) {
    return LoyaltyCardModel(
      shopId: (json['shopId'] as num?)?.toInt() ?? 0,
      shopName: json['shopName'] as String? ?? '',
      barberId: (json['barberId'] as num?)?.toInt() ?? 0,
      barberName: json['barberName'] as String? ?? '',
      programActive: json['programActive'] as bool? ?? false,
      visitsRequired: (json['visitsRequired'] as num?)?.toInt() ?? 0,
      completedCount: (json['completedCount'] as num?)?.toInt() ?? 0,
      remaining: (json['remaining'] as num?)?.toInt() ?? 0,
      rewardAvailable: json['rewardAvailable'] as bool? ?? false,
      rewardsUsed: (json['rewardsUsed'] as num?)?.toInt() ?? 0,
      message: json['message'] as String? ?? '',
      rewardServiceTypeId: (json['rewardServiceTypeId'] as num?)?.toInt(),
      rewardServiceName: json['rewardServiceName'] as String?,
      rewardPending: json['rewardPending'] as bool? ?? false,
    );
  }
}
