import 'package:ayez_ahlaq/features/merchant/orders/presentation/widgets/reject_order_sheet.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => S.load(const Locale('ar')));

  testWidgets('confirming with an empty reason tells the user why', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 874),
        builder: (_, _) => const MaterialApp(
          home: Scaffold(body: RejectOrderSheet(orderId: 1)),
        ),
      ),
    );

    await tester.tap(find.text(S().confirmReject));
    await tester.pump();

    expect(find.text(S().field_required), findsOneWidget);
  });
}
