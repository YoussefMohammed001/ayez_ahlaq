import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/barber/bookings/presentation/widgets/settle_bookings_bar.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester, {
  int selected = 3,
  bool submitting = false,
  double clearance = 0,
  VoidCallback? onSubmit,
}) async {
  await S.load(const Locale('ar'));
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) => MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: Column(
            children: [
              const Expanded(child: SizedBox.expand()),
              SettleBookingsBar(
                selectedCount: selected,
                isSubmitting: submitting,
                bottomClearance: clearance,
                onSubmit: onSubmit ?? () {},
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows how many are selected next to the action', (tester) async {
    await _pump(tester, selected: 3);

    expect(find.text(S().settleSelectedCount(3)), findsOneWidget);
    expect(find.text(S().settleSubmitAction), findsOneWidget);
  });

  testWidgets('pressing the action calls back', (tester) async {
    var pressed = 0;
    await _pump(tester, onSubmit: () => pressed++);

    await tester.tap(find.text(S().settleSubmitAction));

    expect(pressed, 1);
  });

  testWidgets('it stays tappable above the clearance it is given', (
    tester,
  ) async {
    await _pump(tester, clearance: 0);
    final flat = tester.getBottomLeft(find.byType(SettleBookingsBar)).dy;
    final buttonFlat = tester.getBottomLeft(find.byType(ElevatedButton)).dy;

    await _pump(tester, clearance: 40);
    final buttonRaised = tester.getBottomLeft(find.byType(ElevatedButton)).dy;

    expect(buttonRaised, lessThan(buttonFlat));
    expect(buttonFlat - buttonRaised, closeTo(40, 0.5));
    expect(flat, greaterThan(0));
  });
}
