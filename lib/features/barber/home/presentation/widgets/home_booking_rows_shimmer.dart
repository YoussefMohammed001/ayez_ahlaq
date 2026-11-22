import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/widgets/shimmer_box.dart';

class HomeBookingRowsShimmer extends StatelessWidget {
  final int count;

  const HomeBookingRowsShimmer({super.key, this.count = 2});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < count; index++)
          Container(
            padding: EdgeInsets.all(12.w),
            margin: EdgeInsets.only(bottom: 10.h),
            decoration: BoxDecoration(
              color: context.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: context.colorScheme.outline),
            ),
            child: Row(
              children: [
                ShimmerBox(width: 44.r, height: 44.r, radius: 22.r),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(width: 140.w),
                      SizedBox(height: 8.h),
                      ShimmerBox(width: 90.w, height: 11.h),
                    ],
                  ),
                ),
                ShimmerBox(width: 56.w, height: 22.h, radius: 11.r),
              ],
            ),
          ),
      ],
    );
  }
}
