import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/routes/route_paths.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../../../generated/l10n.dart';
import '../../../subscription/presentation/manager/merchant_subscription_cubit.dart';
import '../../../subscription/presentation/manager/merchant_subscription_state.dart';
import '../../../subscription/presentation/widgets/subscription_home_card.dart';
import 'dashboard_attention_section.dart';
import 'dashboard_inventory_section.dart';
import 'dashboard_live_offers.dart';
import 'dashboard_note.dart';
import 'dashboard_orders_breakdown.dart';
import 'dashboard_overview_grid.dart';
import 'dashboard_recent_orders.dart';
import 'dashboard_stock_lists.dart';

class DashboardContent extends StatelessWidget {
  final VoidCallback onGoToOrders;
  final VoidCallback onGoToProducts;

  const DashboardContent({
    super.key,
    required this.onGoToOrders,
    required this.onGoToProducts,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BlocBuilder<MerchantSubscriptionCubit, MerchantSubscriptionState>(
          builder: (context, state) {
            final subscription = state.subscription;
            if (subscription == null) return const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.only(bottom: 18.h),
              child: SubscriptionHomeCard(
                subscription: subscription,
                onTap: () => context.push(Routes.merchantSubscriptionScreen),
              ),
            );
          },
        ),
        DashboardAttentionSection(
          onGoToOrders: onGoToOrders,
          onGoToProducts: onGoToProducts,
        ),
        SectionTitle(title: S().overviewTitle),
        DashboardOverviewGrid(onGoToOrders: onGoToOrders),
        SectionTitle(
          title: S().latestOrders,
          actionLabel: S().allOrders,
          onAction: onGoToOrders,
        ),
        const DashboardOrdersBreakdown(),
        const DashboardRecentOrders(),
        const DashboardInventorySection(),
        const DashboardStockLists(),
        const DashboardLiveOffers(),
        SizedBox(height: 18.h),
        const DashboardNote(),
      ],
    );
  }
}
