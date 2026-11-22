import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../generated/l10n.dart';
import 'day_time_field.dart';

class ApplyHoursToAllCard extends StatefulWidget {
  final String initialOpenTime;
  final String initialCloseTime;
  final void Function(String openTime, String closeTime) onApply;

  const ApplyHoursToAllCard({
    super.key,
    required this.initialOpenTime,
    required this.initialCloseTime,
    required this.onApply,
  });

  @override
  State<ApplyHoursToAllCard> createState() => _ApplyHoursToAllCardState();
}

class _ApplyHoursToAllCardState extends State<ApplyHoursToAllCard> {
  late String _openTime = widget.initialOpenTime;
  late String _closeTime = widget.initialCloseTime;

  bool get _canApply => _openTime != _closeTime;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return AppCard(
      margin: EdgeInsets.only(bottom: 14.h),
      borderColor: context.semantic.accentStrong,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S().applyHoursToAllTitle,
            style: TextStyle(
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            S().applyHoursToAllHint,
            style: TextStyle(fontSize: 11.sp, color: scheme.onSurfaceVariant),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: DayTimeField(
                  label: S().openTimeLabel,
                  time: _openTime,
                  onChanged: (value) => setState(() => _openTime = value),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: DayTimeField(
                  label: S().closeTimeLabel,
                  time: _closeTime,
                  onChanged: (value) => setState(() => _closeTime = value),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: Size.fromHeight(44.h),
              foregroundColor: context.semantic.accentStrong,
              side: BorderSide(color: context.semantic.accentStrong),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            onPressed: _canApply
                ? () => widget.onApply(_openTime, _closeTime)
                : null,
            child: Text(
              S().applyHoursToAllAction,
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
