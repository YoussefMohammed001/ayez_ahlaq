import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/widgets/shimmer_box.dart';

class HomeStatsShimmer extends StatelessWidget {
  const HomeStatsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < 3; index++) ...[
          if (index > 0) SizedBox(width: 10.w),
          Expanded(
            child: ShimmerBox(height: 62.h, radius: 14.r),
          ),
        ],
      ],
    );
  }
}
