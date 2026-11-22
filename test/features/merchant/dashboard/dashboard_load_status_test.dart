import 'package:ayez_ahlaq/features/merchant/dashboard/domain/entities/merchant_dashboard.dart';
import 'package:ayez_ahlaq/features/merchant/dashboard/presentation/helpers/dashboard_load_status.dart';
import 'package:ayez_ahlaq/features/merchant/dashboard/presentation/manager/merchant_dashboard_state.dart';
import 'package:ayez_ahlaq/features/merchant/discounts/presentation/manager/merchant_discounts_state.dart';
import 'package:ayez_ahlaq/features/merchant/documents/presentation/manager/merchant_documents_state.dart';
import 'package:ayez_ahlaq/features/merchant/orders/presentation/manager/merchant_orders_state.dart';
import 'package:ayez_ahlaq/features/merchant/products/presentation/manager/merchant_products_state.dart';
import 'package:ayez_ahlaq/features/merchant/subscription/domain/entities/subscription.dart';
import 'package:ayez_ahlaq/features/merchant/subscription/presentation/manager/merchant_subscription_state.dart';
import 'package:flutter_test/flutter_test.dart';

const _finishedDashboard = MerchantDashboardState(
  status: DashboardStatus.success,
  dashboard: MerchantDashboard(
    monthRevenue: 0,
    pendingOrders: 0,
    activeOrders: 0,
    deliveredThisMonth: 0,
    productCount: 0,
    liveDiscounts: 0,
  ),
);

bool _waiting({
  MerchantDashboardState dashboard = _finishedDashboard,
  OrdersStatus orders = OrdersStatus.success,
  ProductsStatus products = ProductsStatus.success,
  DocumentsStatus documents = DocumentsStatus.success,
  DiscountsStatus discounts = DiscountsStatus.success,
  MerchantSubscriptionState? subscription,
}) => DashboardLoadStatus.isWaiting(
  dashboard: dashboard,
  orders: MerchantOrdersState(status: orders),
  products: MerchantProductsState(status: products),
  documents: MerchantDocumentsState(status: documents),
  discounts: MerchantDiscountsState(status: discounts),
  subscription:
      subscription ??
      const MerchantSubscriptionState(
        status: MerchantSubscriptionStatus.success,
        subscription: Subscription(
          hasSubscription: false,
          fee: 0,
          autoCharge: false,
        ),
      ),
);

void main() {
  test('everything finished, even with nothing to show, is not waiting', () {
    expect(_waiting(), isFalse);
  });

  test('nothing started yet is waiting', () {
    expect(
      DashboardLoadStatus.isWaiting(
        dashboard: const MerchantDashboardState(),
        orders: const MerchantOrdersState(),
        products: const MerchantProductsState(),
        documents: const MerchantDocumentsState(),
        discounts: const MerchantDiscountsState(),
        subscription: const MerchantSubscriptionState(),
      ),
      isTrue,
    );
  });

  test('one slow list keeps the whole dashboard waiting', () {
    expect(_waiting(orders: OrdersStatus.loading), isTrue);
    expect(_waiting(products: ProductsStatus.loading), isTrue);
    expect(_waiting(documents: DocumentsStatus.loading), isTrue);
    expect(_waiting(discounts: DiscountsStatus.loading), isTrue);
  });

  test('the overview numbers still loading keep it waiting', () {
    expect(
      _waiting(
        dashboard: const MerchantDashboardState(
          status: DashboardStatus.loading,
        ),
      ),
      isTrue,
    );
  });

  test('a failed request stops the waiting so the page can show it', () {
    expect(_waiting(orders: OrdersStatus.failure), isFalse);
    expect(
      _waiting(
        dashboard: const MerchantDashboardState(
          status: DashboardStatus.failure,
        ),
      ),
      isFalse,
    );
  });
}
