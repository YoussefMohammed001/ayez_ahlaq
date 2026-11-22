import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/di/sl.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/entities/loyalty_card.dart';
import '../manager/shop_loyalty_cubit.dart';
import '../manager/shop_loyalty_state.dart';
import 'shop_loyalty_progress_row.dart';

class ShopLoyaltySection extends StatelessWidget {
  final int shopId;
  final int visitsRequired;

  const ShopLoyaltySection({
    super.key,
    required this.shopId,
    required this.visitsRequired,
  });

  static List<LoyaltyCard> started(List<LoyaltyCard> cards) => cards
      .where(
        (card) =>
            card.completedCount > 0 ||
            card.rewardAvailable ||
            card.rewardPending,
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return BlocProvider(
      create: (_) => sl<ShopLoyaltyCubit>()..load(shopId),
      child: Padding(
        padding: EdgeInsets.only(top: 14.h),
        child: AppCard(
          borderColor: context.semantic.accentStrong,
          padding: EdgeInsets.all(14.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.card_giftcard_rounded,
                    size: 20.r,
                    color: context.semantic.accentStrong,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    S().loyaltyProgramTitle,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              Text(
                S().loyaltyShopRule(visitsRequired),
                style: TextStyle(
                  fontSize: 12.sp,
                  height: 1.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              BlocBuilder<ShopLoyaltyCubit, ShopLoyaltyState>(
                builder: (context, state) {
                  final cards = started(state.loyalty?.cards ?? const []);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final card in cards)
                        ShopLoyaltyProgressRow(card: card),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
