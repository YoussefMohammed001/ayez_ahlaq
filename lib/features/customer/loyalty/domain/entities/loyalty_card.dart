import 'package:equatable/equatable.dart';

class LoyaltyCard extends Equatable {
  final int shopId;
  final String shopName;
  final int barberId;
  final String barberName;
  final bool programActive;
  final int visitsRequired;
  final int completedCount;
  final int remaining;
  final bool rewardAvailable;
  final int rewardsUsed;
  final String message;
  final int? rewardServiceTypeId;
  final String? rewardServiceName;
  final bool rewardPending;

  const LoyaltyCard({
    required this.shopId,
    required this.shopName,
    required this.barberId,
    required this.barberName,
    required this.programActive,
    required this.visitsRequired,
    required this.completedCount,
    required this.remaining,
    required this.rewardAvailable,
    required this.rewardsUsed,
    required this.message,
    this.rewardServiceTypeId,
    this.rewardServiceName,
    this.rewardPending = false,
  });

  int get stampsShown => completedCount.clamp(0, visitsRequired);

  bool get rewardReady => rewardAvailable && !rewardPending;

  bool rewardCovers(int? serviceTypeId) =>
      rewardReady &&
      serviceTypeId != null &&
      rewardServiceTypeId == serviceTypeId;

  @override
  List<Object?> get props => [
    shopId,
    shopName,
    barberId,
    barberName,
    programActive,
    visitsRequired,
    completedCount,
    remaining,
    rewardAvailable,
    rewardsUsed,
    message,
    rewardServiceTypeId,
    rewardServiceName,
    rewardPending,
  ];
}
