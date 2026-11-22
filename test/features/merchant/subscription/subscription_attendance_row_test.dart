import 'package:ayez_ahlaq/features/merchant/subscription/presentation/widgets/subscription_attendance_row.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, bool enabled) async {
  await S.load(const Locale('ar'));
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) => MaterialApp(
        home: Scaffold(body: SubscriptionAttendanceRow(enabled: enabled)),
      ),
    ),
  );
}

void main() {
  testWidgets('shows that the plan includes attendance', (tester) async {
    await _pump(tester, true);

    expect(find.text(S().subscriptionAttendanceLabel), findsOneWidget);
    expect(find.text(S().subscriptionAttendanceOn), findsOneWidget);
    expect(find.text(S().subscriptionAttendanceOff), findsNothing);
  });

  testWidgets('shows that the plan does not include attendance', (
    tester,
  ) async {
    await _pump(tester, false);

    expect(find.text(S().subscriptionAttendanceOff), findsOneWidget);
    expect(find.text(S().subscriptionAttendanceOn), findsNothing);
  });
}
