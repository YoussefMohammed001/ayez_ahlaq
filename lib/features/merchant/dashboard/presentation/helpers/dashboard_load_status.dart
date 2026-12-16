import '../../../discounts/presentation/manager/merchant_discounts_state.dart';
import '../../../documents/presentation/manager/merchant_documents_state.dart';
import '../../../orders/presentation/manager/merchant_orders_state.dart';
import '../../../products/presentation/manager/merchant_products_state.dart';
import '../../../subscription/presentation/manager/merchant_subscription_state.dart';
import '../manager/merchant_dashboard_state.dart';

class DashboardLoadStatus {
  const DashboardLoadStatus._();

  static bool isWaiting({
    required MerchantDashboardState dashboard,
    required MerchantOrdersState orders,
    required MerchantProductsState products,
    required MerchantDocumentsState documents,
    required MerchantDiscountsState discounts,
    required MerchantSubscriptionState subscription,
  }) =>
      (dashboard.dashboard == null &&
          dashboard.status != DashboardStatus.failure) ||
      (orders.allOrders.isEmpty &&
          (orders.status == OrdersStatus.initial ||
              orders.status == OrdersStatus.loading)) ||
      (products.products.isEmpty &&
          (products.status == ProductsStatus.initial ||
              products.status == ProductsStatus.loading)) ||
      (documents.documents.isEmpty &&
          (documents.status == DocumentsStatus.initial ||
              documents.status == DocumentsStatus.loading)) ||
      (discounts.discounts.isEmpty &&
          (discounts.status == DiscountsStatus.initial ||
              discounts.status == DiscountsStatus.loading)) ||
      (subscription.subscription == null &&
          (subscription.status == MerchantSubscriptionStatus.initial ||
              subscription.status == MerchantSubscriptionStatus.loading));
}
