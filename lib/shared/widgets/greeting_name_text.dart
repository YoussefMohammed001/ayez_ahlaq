import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/extensions/ext_theme.dart';
import '../../core/theme/heading_styles.dart';
import '../../core/widgets/shimmer_box.dart';

class GreetingNameText extends StatelessWidget {
  final String name;

  const GreetingNameText({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    if (name.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 3.h),
        child: ShimmerBox(width: 140.w, height: 18.h),
      );
    }

    return Text(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: HeadingStyles.h4.copyWith(color: context.colorScheme.onSurface),
    );
  }
}
