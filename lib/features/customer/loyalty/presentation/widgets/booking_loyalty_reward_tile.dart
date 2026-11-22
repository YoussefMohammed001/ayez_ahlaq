import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/theme/styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/entities/loyalty_card.dart';
import '../manager/shop_loyalty_cubit.dart';
import '../manager/shop_loyalty_state.dart';

class BookingLoyaltyRewardTile extends StatelessWidget {
  final int? barberId;
  final int? serviceTypeId;
  final bool useReward;
  final ValueChanged<bool> onChanged;

  const BookingLoyaltyRewardTile({
    super.key,
    required this.barberId,
    required this.serviceTypeId,
    required this.useReward,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShopLoyaltyCubit, ShopLoyaltyState>(
      builder: (context, state) {
        final card = state.rewardCardFor(barberId);
        if (card == null) return const SizedBox.shrink();

        return Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: AppCard(
            borderColor: context.semantic.accentStrong,
            padding: EdgeInsets.all(14.r),
            child: card.rewardCovers(serviceTypeId)
                ? _switchRow(context, card)
                : _otherServiceNotice(context, card),
          ),
        );
      },
    );
  }

  Widget _switchRow(BuildContext context, LoyaltyCard card) {
    final accent = context.semantic.accentStrong;

    return Row(
      children: [
        Icon(Icons.card_giftcard_rounded, color: accent, size: 22.r),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S().loyaltyUseRewardTitle,
                style: font13w700.copyWith(color: accent),
              ),
              SizedBox(height: 2.h),
              Text(
                useReward
                    ? S().loyaltyUseRewardOn(
                        card.rewardServiceName ?? '',
                        card.barberName,
                      )
                    : S().loyaltyUseRewardOff,
                style: font12w500.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: useReward,
          onChanged: onChanged,
          activeThumbColor: accent,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }

  Widget _otherServiceNotice(BuildContext context, LoyaltyCard card) {
    final accent = context.semantic.accentStrong;

    return Row(
      children: [
        Icon(Icons.card_giftcard_rounded, color: accent, size: 22.r),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            S().loyaltyRewardOtherService(
              card.barberName,
              card.rewardServiceName ?? '',
            ),
            style: font12w700.copyWith(color: accent),
          ),
        ),
      ],
    );
  }
}
