import 'package:ayez_ahlaq/features/merchant/dashboard/presentation/manager/merchant_dashboard_cubit.dart';
import 'package:ayez_ahlaq/features/merchant/dashboard/presentation/manager/merchant_dashboard_state.dart';
import 'package:ayez_ahlaq/features/merchant/dashboard/presentation/widgets/dashboard_load_gate.dart';
import 'package:ayez_ahlaq/features/merchant/dashboard/presentation/widgets/dashboard_loading_placeholder.dart';
import 'package:ayez_ahlaq/features/merchant/dashboard/domain/entities/merchant_dashboard.dart';
import 'package:ayez_ahlaq/features/merchant/discounts/presentation/manager/merchant_discounts_cubit.dart';
import 'package:ayez_ahlaq/features/merchant/discounts/presentation/manager/merchant_discounts_state.dart';
import 'package:ayez_ahlaq/features/merchant/documents/presentation/manager/merchant_documents_cubit.dart';
import 'package:ayez_ahlaq/features/merchant/documents/presentation/manager/merchant_documents_state.dart';
import 'package:ayez_ahlaq/features/merchant/orders/presentation/manager/merchant_orders_cubit.dart';
import 'package:ayez_ahlaq/features/merchant/orders/presentation/manager/merchant_orders_state.dart';
import 'package:ayez_ahlaq/features/merchant/products/presentation/manager/merchant_products_cubit.dart';
import 'package:ayez_ahlaq/features/merchant/products/presentation/manager/merchant_products_state.dart';
import 'package:ayez_ahlaq/features/merchant/subscription/domain/entities/subscription.dart';
import 'package:ayez_ahlaq/features/merchant/subscription/presentation/manager/merchant_subscription_cubit.dart';
import 'package:ayez_ahlaq/features/merchant/subscription/presentation/manager/merchant_subscription_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _Dashboard extends Cubit<MerchantDashboardState>
    implements MerchantDashboardCubit {
  _Dashboard(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Orders extends Cubit<MerchantOrdersState>
    implements MerchantOrdersCubit {
  _Orders(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Products extends Cubit<MerchantProductsState>
    implements MerchantProductsCubit {
  _Products(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Documents extends Cubit<MerchantDocumentsState>
    implements MerchantDocumentsCubit {
  _Documents(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Discounts extends Cubit<MerchantDiscountsState>
    implements MerchantDiscountsCubit {
  _Discounts(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Subscription extends Cubit<MerchantSubscriptionState>
    implements MerchantSubscriptionCubit {
  _Subscription(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

const _dashboard = MerchantDashboardState(
  status: DashboardStatus.success,
  dashboard: MerchantDashboard(
    pendingOrders: 0,
    activeOrders: 0,
    deliveredThisMonth: 0,
    monthRevenue: 0,
    productCount: 0,
    liveDiscounts: 0,
  ),
);

const _subscription = MerchantSubscriptionState(
  status: MerchantSubscriptionStatus.success,
  subscription: Subscription(hasSubscription: false, fee: 0, autoCharge: false),
);

Future<void> _open(
  WidgetTester tester, {
  MerchantDashboardState dashboard = const MerchantDashboardState(),
  MerchantOrdersState orders = const MerchantOrdersState(),
  MerchantSubscriptionState subscription = const MerchantSubscriptionState(),
}) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) => MultiBlocProvider(
        providers: [
          BlocProvider<MerchantDashboardCubit>.value(
            value: _Dashboard(dashboard),
          ),
          BlocProvider<MerchantOrdersCubit>.value(value: _Orders(orders)),
          BlocProvider<MerchantProductsCubit>.value(
            value: _Products(
              const MerchantProductsState(status: ProductsStatus.success),
            ),
          ),
          BlocProvider<MerchantDocumentsCubit>.value(
            value: _Documents(
              const MerchantDocumentsState(status: DocumentsStatus.success),
            ),
          ),
          BlocProvider<MerchantDiscountsCubit>.value(
            value: _Discounts(
              const MerchantDiscountsState(status: DiscountsStatus.success),
            ),
          ),
          BlocProvider<MerchantSubscriptionCubit>.value(
            value: _Subscription(subscription),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: DashboardLoadGate(child: Text('content'))),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows the shimmer while nothing has loaded', (tester) async {
    await _open(tester);

    expect(find.byType(DashboardLoadingPlaceholder), findsOneWidget);
    expect(find.text('content'), findsNothing);
  });

  testWidgets('keeps the shimmer while one request is still running', (
    tester,
  ) async {
    await _open(
      tester,
      dashboard: _dashboard,
      subscription: _subscription,
      orders: const MerchantOrdersState(status: OrdersStatus.loading),
    );

    expect(find.byType(DashboardLoadingPlaceholder), findsOneWidget);
    expect(find.text('content'), findsNothing);
  });

  testWidgets('shows the real content once everything came back', (
    tester,
  ) async {
    await _open(
      tester,
      dashboard: _dashboard,
      subscription: _subscription,
      orders: const MerchantOrdersState(status: OrdersStatus.success),
    );

    expect(find.byType(DashboardLoadingPlaceholder), findsNothing);
    expect(find.text('content'), findsOneWidget);
  });
}
