import 'package:ayez_ahlaq/core/widgets/avatar_circle.dart';
import 'package:ayez_ahlaq/core/widgets/shimmer_box.dart';
import 'package:ayez_ahlaq/shared/widgets/greeting_avatar.dart';
import 'package:ayez_ahlaq/shared/widgets/greeting_name_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => ScreenUtilInit(
  designSize: const Size(402, 874),
  builder: (_, __) => MaterialApp(home: Scaffold(body: child)),
);

void main() {
  testWidgets('an empty name shows shimmer and never a question mark', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const Column(
          children: [
            GreetingNameText(name: ''),
            GreetingAvatar(name: ''),
          ],
        ),
      ),
    );

    expect(find.byType(ShimmerBox), findsNWidgets(2));
    expect(find.byType(AvatarCircle), findsNothing);
    expect(find.text('؟'), findsNothing);
    expect(find.text('?'), findsNothing);
  });

  testWidgets('a loaded name shows the text and its first letter', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const Column(
          children: [
            GreetingNameText(name: 'Men'),
            GreetingAvatar(name: 'Men'),
          ],
        ),
      ),
    );

    expect(find.byType(ShimmerBox), findsNothing);
    expect(find.text('Men'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
  });
}
