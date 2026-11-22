import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/info_row.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/entities/barber_loyalty_status.dart';

class BarberLoyaltyDetails extends StatelessWidget {
  final BarberLoyaltyStatus loyalty;

  const BarberLoyaltyDetails({super.key, required this.loyalty});

  static String _date(DateTime? date) => date == null
      ? '-'
      : '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final daysLeft = loyalty.daysLeft;

    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 2.h),
      child: Column(
        children: [
          InfoRow(
            icon: Icons.content_cut_rounded,
            label: S().barberLoyaltyVisitsRow,
            value: '${loyalty.visitsRequired}',
          ),
          InfoRow(
            icon: Icons.date_range_outlined,
            label: S().barberLoyaltyPeriodRow,
            value: S().barberLoyaltyPeriodValue(
              _date(loyalty.startDate),
              _date(loyalty.endDate),
            ),
          ),
          if (daysLeft != null)
            InfoRow(
              icon: Icons.hourglass_bottom_rounded,
              label: S().barberLoyaltyDaysLeftRow,
              value: S().barberLoyaltyDaysLeftValue(daysLeft),
            ),
          InfoRow(
            icon: Icons.autorenew_rounded,
            label: S().barberLoyaltyAutoRenewRow,
            value: loyalty.autoRenew
                ? S().barberLoyaltyOn
                : S().barberLoyaltyStopped,
          ),
          InfoRow(
            icon: Icons.people_outline_rounded,
            label: S().barberLoyaltyCustomersRow,
            value: '${loyalty.customersTracked}',
            showDivider: false,
          ),
        ],
      ),
    );
  }
}
