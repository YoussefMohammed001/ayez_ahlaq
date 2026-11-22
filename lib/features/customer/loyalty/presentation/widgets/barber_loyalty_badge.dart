import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/entities/loyalty_card.dart';
import '../manager/shop_loyalty_cubit.dart';
import 'loyalty_card_labels.dart';
import '../manager/shop_loyalty_state.dart';

class BarberLoyaltyBadge extends StatelessWidget {
  final int barberId;

  const BarberLoyaltyBadge({super.key, required this.barberId});

  static LoyaltyCard? cardOf(List<LoyaltyCard> cards, int barberId) {
    for (final card in cards) {
      if (card.barberId == barberId && card.programActive) return card;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShopLoyaltyCubit, ShopLoyaltyState>(
      builder: (context, state) {
        final card = cardOf(state.loyalty?.cards ?? const [], barberId);
        if (card == null) return const SizedBox.shrink();
        if (!card.rewardAvailable &&
            !card.rewardPending &&
            card.completedCount == 0) {
          return const SizedBox.shrink();
        }

        final accent = context.semantic.accentStrong;
        final label = card.rewardPending
            ? S().loyaltyBarberReserved
            : card.rewardReady
            ? card.readyLabel
            : S().loyaltyBarberProgress(
                '${card.stampsShown}',
                '${card.visitsRequired}',
              );

        return Padding(
          padding: EdgeInsets.only(top: 8.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.card_giftcard_rounded, size: 14.r, color: accent),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
