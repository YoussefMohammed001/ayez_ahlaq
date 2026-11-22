import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/widgets/shimmer_box.dart';
import 'dashboard_skeleton.dart';

class DashboardLoadingPlaceholder extends StatelessWidget {
  const DashboardLoadingPlaceholder({super.key});

  Widget _title() => Padding(
    padding: EdgeInsets.only(top: 18.h, bottom: 10.h),
    child: ShimmerBox(width: 120.w, height: 16.h),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(height: 64.h, radius: 14.r),
        _title(),
        const DashboardSkeleton(),
        _title(),
        for (var index = 0; index < 3; index++)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: ShimmerBox(height: 84.h, radius: 14.r),
          ),
        _title(),
        ShimmerBox(height: 120.h, radius: 14.r),
      ],
    );
  }
}
