import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/splash/presentation/widgets/scissors_loader.dart';
import 'package:ayez_ahlaq/features/splash/presentation/widgets/scissors_painter.dart';
import 'package:ayez_ahlaq/features/splash/presentation/widgets/snip_motion.dart';
import 'package:ayez_ahlaq/features/splash/presentation/widgets/splash_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

double _opacityOf(WidgetTester tester, String text) {
  final fade = tester.widget<FadeTransition>(
    find
        .ancestor(of: find.text(text), matching: find.byType(FadeTransition))
        .first,
  );
  return fade.opacity.value;
}

void main() {
  testWidgets('the texts appear one after the other as the intro plays', (
    tester,
  ) async {
    final controller = AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(milliseconds: 1100),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 874),
        builder: (_, _) => MaterialApp(
          theme: lightTheme,
          home: Scaffold(
            body: SplashBody(intro: controller, title: 'title', tagline: 'tag'),
          ),
        ),
      ),
    );

    expect(_opacityOf(tester, 'title'), 0);
    expect(_opacityOf(tester, 'tag'), 0);

    controller.value = 0.6;
    await tester.pump();
    expect(_opacityOf(tester, 'title'), greaterThan(0.5));
    expect(_opacityOf(tester, 'tag'), lessThan(_opacityOf(tester, 'title')));

    controller.value = 1;
    await tester.pump();
    expect(_opacityOf(tester, 'title'), 1);
    expect(_opacityOf(tester, 'tag'), 1);
  });

  testWidgets('the loader is a snipping scissors under the tagline', (
    tester,
  ) async {
    final controller = AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(milliseconds: 1100),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 874),
        builder: (_, _) => MaterialApp(
          theme: lightTheme,
          home: Scaffold(
            body: SplashBody(intro: controller, title: 'title', tagline: 'tag'),
          ),
        ),
      ),
    );
    controller.value = 1;
    await tester.pump();

    final loader = find.byKey(const Key('splash-loader'));
    expect(loader, findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      tester.getCenter(loader).dy,
      greaterThan(tester.getCenter(find.text('tag')).dy),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the blades keep opening and closing', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 874),
        builder: (_, _) => const MaterialApp(
          home: Scaffold(
            body: Center(child: ScissorsLoader(color: Colors.brown)),
          ),
        ),
      ),
    );

    double angle() {
      final paint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(ScissorsLoader),
          matching: find.byType(CustomPaint),
        ),
      );
      return (paint.painter! as ScissorsPainter).angle;
    }

    final closed = angle();
    await tester.pump(const Duration(milliseconds: 260));
    final open = angle();
    await tester.pump(const Duration(milliseconds: 260));
    final closedAgain = angle();

    expect(open, greaterThan(closed + 0.2));
    expect((closedAgain - closed).abs(), lessThan(0.05));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the motion never stops dead in the middle of a snip', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 874),
        builder: (_, _) => const MaterialApp(
          home: Scaffold(
            body: Center(child: ScissorsLoader(color: Colors.brown)),
          ),
        ),
      ),
    );
    double angle() =>
        (tester
                    .widget<CustomPaint>(
                      find.descendant(
                        of: find.byType(ScissorsLoader),
                        matching: find.byType(CustomPaint),
                      ),
                    )
                    .painter!
                as ScissorsPainter)
            .angle;

    var previous = angle();
    var stalled = 0;
    for (var frame = 0; frame < 48; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      final current = angle();
      if ((current - previous).abs() < 0.0005) stalled++;
      previous = current;
    }

    expect(stalled, lessThanOrEqualTo(2));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('one cycle goes closed, open, closed with no jump at the wrap', () {
    expect(SnipMotion.opening(0), 0);
    expect(SnipMotion.opening(0.25), closeTo(0.5, 1e-9));
    expect(SnipMotion.opening(0.5), closeTo(1, 1e-9));
    expect(SnipMotion.opening(0.75), closeTo(0.5, 1e-9));
    expect(SnipMotion.opening(1), closeTo(0, 1e-9));
  });

  testWidgets('it keeps snipping for as long as the splash lasts', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 874),
        builder: (_, _) => const MaterialApp(
          home: Scaffold(
            body: Center(child: ScissorsLoader(color: Colors.brown)),
          ),
        ),
      ),
    );
    double angle() =>
        (tester
                    .widget<CustomPaint>(
                      find.descendant(
                        of: find.byType(ScissorsLoader),
                        matching: find.byType(CustomPaint),
                      ),
                    )
                    .painter!
                as ScissorsPainter)
            .angle;

    var wasOpen = false;
    var openings = 0;
    for (var frame = 0; frame < 190; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      final open = angle() > 0.38;
      if (open && !wasOpen) openings++;
      wasOpen = open;
    }

    expect(openings, greaterThanOrEqualTo(5));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
