import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/widgets/primary_cta_button.dart';
import '../../../../../generated/l10n.dart';

class SettleBookingsBar extends StatelessWidget {
  final int selectedCount;
  final bool isSubmitting;
  final VoidCallback onSubmit;
  final double bottomClearance;

  const SettleBookingsBar({
    super.key,
    required this.selectedCount,
    required this.isSubmitting,
    required this.onSubmit,
    this.bottomClearance = 0,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final accent = context.semantic.accentStrong;

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h + bottomClearance),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
        border: Border(top: BorderSide(color: scheme.outline)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18.r,
            offset: Offset(0, -4.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(100.r),
              border: Border.all(color: accent),
            ),
            child: Text(
              S().settleSelectedCount(selectedCount),
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: PrimaryCtaButton(
              label: S().settleSubmitAction,
              isLoading: isSubmitting,
              onPressed: onSubmit,
            ),
          ),
        ],
      ),
    );
  }
}
