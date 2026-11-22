import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/entities/loyalty_card.dart';
import 'loyalty_stamps_row.dart';

class LoyaltyCardTile extends StatelessWidget {
  final LoyaltyCard card;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;

  const LoyaltyCardTile({
    super.key,
    required this.card,
    this.onTap,
    this.margin,
  });

  String _status() {
    if (!card.programActive) return S().loyaltyCardEnded;
    if (card.rewardPending) {
      return S().loyaltyCardRewardReserved;
    }
    if (card.rewardReady) return S().loyaltyCardRewardReady;
    return S().loyaltyCardRemaining(card.remaining);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final semantic = context.semantic;
    final highlighted = card.programActive && card.rewardReady;

    return AppCard(
      margin: margin ?? EdgeInsets.only(bottom: 12.h),
      borderColor: highlighted ? semantic.accentStrong : null,
      onTap: onTap,
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            card.shopName,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            S().loyaltyCardBarberLine(card.barberName),
            style: TextStyle(fontSize: 12.sp, color: scheme.onSurfaceVariant),
          ),
          SizedBox(height: 14.h),
          LoyaltyStampsRow(
            total: card.visitsRequired,
            filled: card.stampsShown,
            rewardReady: card.rewardReady,
          ),
          SizedBox(height: 12.h),
          Text(
            _status(),
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w700,
              color: highlighted ? semantic.accentStrong : scheme.onSurface,
            ),
          ),
          if (card.rewardReady && card.rewardServiceName != null) ...[
            SizedBox(height: 4.h),
            Text(
              S().loyaltyCardRewardForService(card.rewardServiceName!),
              style: TextStyle(
                fontSize: 11.5.sp,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          if (card.rewardsUsed > 0) ...[
            SizedBox(height: 4.h),
            Text(
              S().loyaltyCardRewardsUsed('${card.rewardsUsed}'),
              style: TextStyle(
                fontSize: 11.5.sp,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
