import 'package:ayez_ahlaq/features/merchant/orders/data/models/purchase_order_model.dart';
import 'package:ayez_ahlaq/shared/widgets/contact_phone_row.dart';
import 'package:ayez_ahlaq/features/merchant/orders/presentation/widgets/order_shop_contact_card.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Map<String, dynamic> extra) async {
  final order = PurchaseOrderModel.fromJson({
    'id': 1,
    'code': 'PO-1',
    'shopName': "Men's Club",
    'barberName': 'Adam',
    'status': 'PENDING',
    'fulfillmentType': 'PICKUP_AT_BRANCH',
    'items': <dynamic>[],
    'nextStatuses': <dynamic>[],
    'total': 20,
    ...extra,
  });
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) => MaterialApp(
        home: Scaffold(body: OrderShopContactCard(order: order)),
      ),
    ),
  );
}

void main() {
  setUpAll(() => S.load(const Locale('ar')));

  testWidgets('the same number from shop and barber shows one row', (
    tester,
  ) async {
    await _pump(tester, {
      'shopPhone': '01008451421',
      'barberPhone': '+201008451421',
    });

    expect(find.byType(ContactPhoneRow), findsOneWidget);
    expect(find.text('01008451421'), findsOneWidget);
  });

  testWidgets('two different numbers show two rows', (tester) async {
    await _pump(tester, {
      'shopPhone': '01008451421',
      'barberPhone': '01111111111',
    });

    expect(find.byType(ContactPhoneRow), findsNWidgets(2));
  });

  testWidgets('address and area show for a delivery order', (tester) async {
    await _pump(tester, {
      'fulfillmentType': 'DELIVERY',
      'shopAddress': 'Street 1',
      'shopArea': 'El shourok',
    });

    expect(find.byType(ContactPhoneRow), findsNothing);
    expect(find.text('Street 1، El shourok'), findsOneWidget);
  });

  testWidgets('a pickup order never shows the shop address', (tester) async {
    await _pump(tester, {
      'fulfillmentType': 'PICKUP_AT_BRANCH',
      'shopAddress': 'Street 1',
      'shopArea': 'El shourok',
      'shopPhone': '01008451421',
    });

    expect(find.text('Street 1، El shourok'), findsNothing);
    expect(find.byType(ContactPhoneRow), findsOneWidget);
  });

  testWidgets('nothing shows when the server sent no contact data', (
    tester,
  ) async {
    await _pump(tester, {});

    expect(find.byType(ContactPhoneRow), findsNothing);
    expect(find.text(S().orderContactShopTitle), findsNothing);
  });
}
