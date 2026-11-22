import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../core/widgets/shimmer_box.dart';

class SubHomeLoadingPlaceholder extends StatelessWidget {
  const SubHomeLoadingPlaceholder({super.key});

  Widget _card(double height) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: ShimmerBox(height: height, radius: 14.r),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _card(84.h)),
            SizedBox(width: 12.w),
            Expanded(child: _card(84.h)),
          ],
        ),
        _card(88.h),
        _card(88.h),
        _card(110.h),
        for (var index = 0; index < 3; index++) _card(72.h),
      ],
    );
  }
}
