import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/entities/loyalty_card.dart';
import 'loyalty_card_labels.dart';
import 'loyalty_stamps_row.dart';

class ShopLoyaltyProgressRow extends StatelessWidget {
  final LoyaltyCard card;

  const ShopLoyaltyProgressRow({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            card.rewardPending
                ? '${card.barberName}: ${S().loyaltyBarberReserved}'
                : card.rewardReady
                ? '${card.barberName}: ${card.readyLabel}'
                : S().loyaltyProgressRowLabel(
                    card.barberName,
                    '${card.stampsShown}',
                    '${card.visitsRequired}',
                  ),
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: card.rewardReady
                  ? context.semantic.accentStrong
                  : scheme.onSurface,
            ),
          ),
          SizedBox(height: 8.h),
          LoyaltyStampsRow(
            total: card.visitsRequired,
            filled: card.stampsShown,
            rewardReady: card.rewardReady,
          ),
        ],
      ),
    );
  }
}
