import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../generated/l10n.dart';

class SubscriptionAttendanceRow extends StatelessWidget {
  final bool enabled;
  final double verticalPadding;

  const SubscriptionAttendanceRow({
    super.key,
    required this.enabled,
    this.verticalPadding = 3,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final valueColor = enabled
        ? context.semantic.accentStrong
        : scheme.onSurfaceVariant;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            S().subscriptionAttendanceLabel,
            style: TextStyle(fontSize: 12.sp, color: scheme.onSurfaceVariant),
          ),
          Row(
            children: [
              Icon(
                enabled ? Icons.check_circle_rounded : Icons.cancel_outlined,
                size: 15.r,
                color: valueColor,
              ),
              SizedBox(width: 4.w),
              Text(
                enabled
                    ? S().subscriptionAttendanceOn
                    : S().subscriptionAttendanceOff,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
