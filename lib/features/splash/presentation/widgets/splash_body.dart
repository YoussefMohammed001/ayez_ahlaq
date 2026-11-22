import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/extensions/ext_theme.dart';
import '../../../../core/theme/heading_styles.dart';
import '../../../../core/theme/styles.dart';
import 'scissors_loader.dart';
import 'splash_reveal.dart';

class SplashBody extends StatelessWidget {
  final Animation<double> intro;
  final String title;
  final String tagline;

  const SplashBody({
    super.key,
    required this.intro,
    required this.title,
    required this.tagline,
  });

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final logoScale = intro.drive(
      CurveTween(curve: const Interval(0, 0.55, curve: Curves.easeOutBack)),
    );

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: logoScale,
            child: Container(
              width: 104.r,
              height: 104.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: semantic.accentStrong,
              ),
              child: Icon(
                Icons.content_cut_rounded,
                size: 48.r,
                color: semantic.onAccent,
              ),
            ),
          ),
          SizedBox(height: 24.h),
          SplashReveal(
            intro: intro,
            begin: 0.3,
            end: 0.75,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: HeadingStyles.h1.copyWith(
                color: context.colorScheme.onSurface,
              ),
            ),
          ),
          SizedBox(height: 8.h),
          SplashReveal(
            intro: intro,
            begin: 0.5,
            end: 0.95,
            child: Text(
              tagline,
              textAlign: TextAlign.center,
              style: font14w400.copyWith(color: semantic.accentSoft),
            ),
          ),
          SizedBox(height: 40.h),
          SplashReveal(
            intro: intro,
            begin: 0.35,
            end: 0.7,
            from: Offset.zero,
            child: ScissorsLoader(
              key: const Key('splash-loader'),
              color: semantic.accentStrong,
            ),
          ),
        ],
      ),
    );
  }
}
