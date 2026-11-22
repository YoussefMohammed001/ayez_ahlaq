import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/widgets/latched_loading_switch.dart';
import '../../../discounts/presentation/manager/merchant_discounts_cubit.dart';
import '../../../documents/presentation/manager/merchant_documents_cubit.dart';
import '../../../orders/presentation/manager/merchant_orders_cubit.dart';
import '../../../products/presentation/manager/merchant_products_cubit.dart';
import '../../../subscription/presentation/manager/merchant_subscription_cubit.dart';
import '../helpers/dashboard_load_status.dart';
import '../manager/merchant_dashboard_cubit.dart';
import 'dashboard_loading_placeholder.dart';

class DashboardLoadGate extends StatelessWidget {
  final Widget child;

  const DashboardLoadGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final waiting = DashboardLoadStatus.isWaiting(
      dashboard: context.watch<MerchantDashboardCubit>().state,
      orders: context.watch<MerchantOrdersCubit>().state,
      products: context.watch<MerchantProductsCubit>().state,
      documents: context.watch<MerchantDocumentsCubit>().state,
      discounts: context.watch<MerchantDiscountsCubit>().state,
      subscription: context.watch<MerchantSubscriptionCubit>().state,
    );

    return LatchedLoadingSwitch(
      waiting: waiting,
      placeholder: const DashboardLoadingPlaceholder(),
      child: child,
    );
  }
}
