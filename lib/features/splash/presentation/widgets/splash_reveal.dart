import 'package:flutter/material.dart';

class SplashReveal extends StatelessWidget {
  final Animation<double> intro;
  final double begin;
  final double end;
  final Offset from;
  final Widget child;

  const SplashReveal({
    super.key,
    required this.intro,
    required this.begin,
    required this.end,
    required this.child,
    this.from = const Offset(0, 0.5),
  });

  @override
  Widget build(BuildContext context) {
    final progress = intro.drive(
      CurveTween(curve: Interval(begin, end, curve: Curves.easeOutCubic)),
    );

    return FadeTransition(
      opacity: progress,
      child: SlideTransition(
        position: progress.drive(Tween(begin: from, end: Offset.zero)),
        child: child,
      ),
    );
  }
}
