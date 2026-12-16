import 'package:ayez_ahlaq/features/merchant/orders/data/models/purchase_order_model.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(Map<String, dynamic> extra) => {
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
};

void main() {
  test('contact fields are read when the server sends them', () {
    final order = PurchaseOrderModel.fromJson(
      _json({
        'shopPhone': '01008451421',
        'barberPhone': '+201008451421',
        'shopAddress': 'Mountain View',
        'shopArea': 'El shourok',
      }),
    );

    expect(order.shopPhone, '01008451421');
    expect(order.barberPhone, '+201008451421');
    expect(order.shopAddress, 'Mountain View');
    expect(order.shopArea, 'El shourok');
  });

  test('an order without contact fields still parses', () {
    final order = PurchaseOrderModel.fromJson(_json({}));

    expect(order.shopPhone, isNull);
    expect(order.barberPhone, isNull);
    expect(order.shopAddress, isNull);
    expect(order.shopArea, isNull);
  });

  test('contact fields survive a status change', () {
    final order = PurchaseOrderModel.fromJson(_json({'shopPhone': '0100'}));

    expect(order.copyWith(nextStatuses: const []).shopPhone, '0100');
  });
}
