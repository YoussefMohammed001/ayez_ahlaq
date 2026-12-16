import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/widgets/avatar_circle.dart';
import '../../core/widgets/shimmer_box.dart';

class GreetingAvatar extends StatelessWidget {
  final String name;
  final Widget Function(String initials, double size)? builder;

  const GreetingAvatar({super.key, required this.name, this.builder});

  @override
  Widget build(BuildContext context) {
    final size = 44.r;
    if (name.isEmpty) {
      return ShimmerBox(width: size, height: size, radius: size);
    }

    final initials = name.substring(0, 1);
    return builder?.call(initials, size) ??
        AvatarCircle(initials: initials, size: size);
  }
}
