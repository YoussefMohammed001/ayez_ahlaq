import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/routes/route_paths.dart';
import '../../../discounts/presentation/manager/merchant_discounts_cubit.dart';
import '../../../documents/presentation/manager/merchant_documents_cubit.dart';
import '../../../orders/presentation/manager/merchant_orders_cubit.dart';
import '../../../products/presentation/manager/merchant_products_cubit.dart';
import '../../../subscription/presentation/manager/merchant_subscription_cubit.dart';
import '../manager/merchant_dashboard_cubit.dart';
import '../widgets/dashboard_content.dart';
import '../widgets/dashboard_greeting.dart';
import '../widgets/dashboard_load_gate.dart';

class MerchantDashboardScreen extends StatelessWidget {
  final VoidCallback onGoToOrders;
  final VoidCallback onGoToProducts;
  final VoidCallback onGoToProfile;
  final String businessName;

  const MerchantDashboardScreen({
    super.key,
    required this.onGoToOrders,
    required this.onGoToProducts,
    required this.onGoToProfile,
    required this.businessName,
  });

  Future<void> _refresh(BuildContext context) async {
    await Future.wait([
      context.read<MerchantDashboardCubit>().loadDashboard(),
      context.read<MerchantDiscountsCubit>().loadDiscounts(),
      context.read<MerchantProductsCubit>().loadProducts(),
      context.read<MerchantOrdersCubit>().loadOrders(),
      context.read<MerchantDocumentsCubit>().loadDocuments(),
      context.read<MerchantSubscriptionCubit>().load(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refresh(context),
          child: ListView(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 28.h),
            children: [
              DashboardGreeting(
                businessName: businessName,
                onProfileTap: onGoToProfile,
                onNotificationsTap: () =>
                    context.push(Routes.merchantNotificationsScreen),
              ),
              SizedBox(height: 18.h),
              DashboardLoadGate(
                child: DashboardContent(
                  onGoToOrders: onGoToOrders,
                  onGoToProducts: onGoToProducts,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
