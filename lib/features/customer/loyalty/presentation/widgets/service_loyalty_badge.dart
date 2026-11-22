import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/theme/styles.dart';
import '../../../../../generated/l10n.dart';
import '../manager/shop_loyalty_cubit.dart';
import '../manager/shop_loyalty_state.dart';

class ServiceLoyaltyBadge extends StatelessWidget {
  final int serviceTypeId;

  const ServiceLoyaltyBadge({super.key, required this.serviceTypeId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShopLoyaltyCubit, ShopLoyaltyState>(
      builder: (context, state) {
        final barbers = state.rewardBarbersFor(serviceTypeId);
        if (barbers.isEmpty) return const SizedBox.shrink();

        final accent = context.semantic.accentStrong;

        return Padding(
          padding: EdgeInsets.only(top: 6.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.card_giftcard_rounded, size: 14.r, color: accent),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  S().loyaltyServiceFreeWith(barbers.join('، ')),
                  style: font11w700.copyWith(color: accent),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
