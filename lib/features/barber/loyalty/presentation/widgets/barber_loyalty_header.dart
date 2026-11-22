import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/badge_tone.dart';
import '../../../../../core/widgets/status_badge.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/entities/barber_loyalty_status.dart';
import '../../domain/entities/loyalty_program_state.dart';

class BarberLoyaltyHeader extends StatelessWidget {
  final BarberLoyaltyStatus loyalty;

  const BarberLoyaltyHeader({super.key, required this.loyalty});

  String _description() {
    if (loyalty.isRunning) {
      return S().barberLoyaltyRule(loyalty.visitsRequired);
    }
    final message = loyalty.message;
    return message == null || message.isEmpty
        ? S().barberLoyaltyOffHint
        : message;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final running = loyalty.isRunning;

    return AppCard(
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusBadge(
            label: running ? S().barberLoyaltyRunning : S().barberLoyaltyOff,
            tone: running ? BadgeTone.open : BadgeTone.danger,
          ),
          SizedBox(height: 12.h),
          Text(
            _description(),
            style: TextStyle(
              fontSize: 13.sp,
              height: 1.5,
              color: scheme.onSurface,
            ),
          ),
          if (loyalty.state == LoyaltyProgramState.other) ...[
            SizedBox(height: 8.h),
            Text(
              S().barberLoyaltyOtherState(loyalty.state.name),
              style: TextStyle(fontSize: 11.sp, color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
