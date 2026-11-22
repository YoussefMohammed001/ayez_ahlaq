import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/entities/booking.dart';
import 'package:ayez_ahlaq/features/barber/bookings/presentation/manager/bookings_state.dart';
import 'package:ayez_ahlaq/features/barber/documents/presentation/manager/barber_documents_cubit.dart';
import 'package:ayez_ahlaq/features/barber/documents/presentation/manager/barber_documents_state.dart';
import 'package:ayez_ahlaq/features/barber/home/presentation/widgets/home_alert_cards.dart';
import 'package:ayez_ahlaq/features/barber/home/presentation/widgets/home_booking_rows_shimmer.dart';
import 'package:ayez_ahlaq/features/barber/home/presentation/widgets/home_card_shimmer.dart';
import 'package:ayez_ahlaq/features/barber/home/presentation/widgets/home_pending_section.dart';
import 'package:ayez_ahlaq/features/barber/home/presentation/widgets/home_queue_section.dart';
import 'package:ayez_ahlaq/features/barber/home_service/presentation/manager/home_service_settings_cubit.dart';
import 'package:ayez_ahlaq/features/barber/home_service/presentation/manager/home_service_settings_state.dart';
import 'package:ayez_ahlaq/features/barber/home_service_broadcast/presentation/manager/home_service_broadcast_cubit.dart';
import 'package:ayez_ahlaq/features/barber/home_service_broadcast/presentation/manager/home_service_broadcast_state.dart';
import 'package:ayez_ahlaq/features/barber/home_service_requests/presentation/manager/home_service_requests_cubit.dart';
import 'package:ayez_ahlaq/features/barber/home_service_requests/presentation/manager/home_service_requests_state.dart';
import 'package:ayez_ahlaq/features/barber/storefront/orders/presentation/manager/barber_storefront_orders_cubit.dart';
import 'package:ayez_ahlaq/features/barber/storefront/orders/presentation/manager/barber_storefront_orders_state.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _Orders extends Cubit<BarberStorefrontOrdersState>
    implements BarberStorefrontOrdersCubit {
  _Orders() : super(const BarberStorefrontOrdersState());

  void set(BarberStorefrontOrdersState value) => emit(value);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Documents extends Cubit<BarberDocumentsState>
    implements BarberDocumentsCubit {
  _Documents() : super(const BarberDocumentsState());

  void set(BarberDocumentsState value) => emit(value);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Broadcast extends Cubit<HomeServiceBroadcastState>
    implements HomeServiceBroadcastCubit {
  _Broadcast() : super(const HomeServiceBroadcastState());

  void set(HomeServiceBroadcastState value) => emit(value);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Settings extends Cubit<HomeServiceSettingsState>
    implements HomeServiceSettingsCubit {
  _Settings() : super(const HomeServiceSettingsState());

  void set(HomeServiceSettingsState value) => emit(value);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Requests extends Cubit<HomeServiceRequestsState>
    implements HomeServiceRequestsCubit {
  _Requests() : super(const HomeServiceRequestsState());

  void set(HomeServiceRequestsState value) => emit(value);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _pumpApp(WidgetTester tester, Widget child) async {
  await S.load(const Locale('ar'));
  tester.view.physicalSize = const Size(1200, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) => MaterialApp(
        theme: lightTheme,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  bookingStateHelpers();

  group('the bookings sections', () {
    testWidgets(
      'pending shows rows of shimmer while it loads, not "all clear"',
      (tester) async {
        await _pumpApp(
          tester,
          HomePendingSection(
            pending: const <Booking>[],
            isLoading: true,
            onSeeAll: () {},
          ),
        );

        expect(find.byType(HomeBookingRowsShimmer), findsOneWidget);
        expect(find.text(S().homeAllClear), findsNothing);
      },
    );

    testWidgets('pending says all clear once loaded and empty', (tester) async {
      await _pumpApp(
        tester,
        HomePendingSection(
          pending: const <Booking>[],
          isLoading: false,
          onSeeAll: () {},
        ),
      );

      expect(find.byType(HomeBookingRowsShimmer), findsNothing);
      expect(find.text(S().homeAllClear), findsOneWidget);
    });

    testWidgets('the queue shows shimmer while it loads, not "no queue"', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        HomeQueueSection(
          queue: const <Booking>[],
          isLoading: true,
          onSeeAll: () {},
        ),
      );

      expect(find.byType(HomeBookingRowsShimmer), findsOneWidget);
      expect(find.text(S().homeNoQueueToday), findsNothing);
    });

    testWidgets('the queue says nothing today once loaded and empty', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        HomeQueueSection(
          queue: const <Booking>[],
          isLoading: false,
          onSeeAll: () {},
        ),
      );

      expect(find.text(S().homeNoQueueToday), findsOneWidget);
    });
  });

  group('the alert cards', () {
    late _Orders orders;
    late _Documents documents;
    late _Broadcast broadcast;
    late _Settings settings;
    late _Requests requests;

    Future<void> pumpCards(WidgetTester tester) async {
      orders = _Orders();
      documents = _Documents();
      broadcast = _Broadcast();
      settings = _Settings();
      requests = _Requests();
      await _pumpApp(
        tester,
        MultiBlocProvider(
          providers: [
            BlocProvider<BarberStorefrontOrdersCubit>.value(value: orders),
            BlocProvider<BarberDocumentsCubit>.value(value: documents),
            BlocProvider<HomeServiceBroadcastCubit>.value(value: broadcast),
            BlocProvider<HomeServiceSettingsCubit>.value(value: settings),
            BlocProvider<HomeServiceRequestsCubit>.value(value: requests),
          ],
          child: const HomeAlertCards(),
        ),
      );
    }

    testWidgets('every card holds its own shimmer before its data arrives', (
      tester,
    ) async {
      await pumpCards(tester);

      expect(find.byType(HomeCardShimmer), findsNWidgets(4));
    });

    testWidgets('a card swaps its shimmer when its own data arrives', (
      tester,
    ) async {
      await pumpCards(tester);

      documents.set(
        const BarberDocumentsState(status: DocumentsStatus.success),
      );
      await tester.pump();

      expect(find.byType(HomeCardShimmer), findsNWidgets(3));

      orders.set(
        const BarberStorefrontOrdersState(
          status: StorefrontOrdersStatus.success,
        ),
      );
      broadcast.set(
        const HomeServiceBroadcastState(
          status: HomeServiceBroadcastStatus.success,
        ),
      );
      await tester.pump();

      expect(find.byType(HomeCardShimmer), findsNWidgets(1));
    });

    testWidgets(
      'the home service card waits for both its settings and requests',
      (tester) async {
        await pumpCards(tester);
        settings.set(
          const HomeServiceSettingsState(
            status: HomeServiceSettingsStatus.success,
          ),
        );
        await tester.pump();

        expect(find.byType(HomeCardShimmer), findsNWidgets(4));

        requests.set(
          const HomeServiceRequestsState(
            status: HomeServiceRequestsStatus.success,
          ),
        );
        await tester.pump();

        expect(find.byType(HomeCardShimmer), findsNWidgets(3));
      },
    );

    testWidgets('a failed load drops the shimmer instead of spinning forever', (
      tester,
    ) async {
      await pumpCards(tester);

      documents.set(
        const BarberDocumentsState(status: DocumentsStatus.failure),
      );
      orders.set(
        const BarberStorefrontOrdersState(
          status: StorefrontOrdersStatus.failure,
        ),
      );
      await tester.pump();

      expect(find.byType(HomeCardShimmer), findsNWidgets(2));
    });
  });
}

void bookingStateHelpers() {
  group('bookings state', () {
    test('a first load is nothing yet and still waiting', () {
      expect(const BookingsState().isPendingFirstLoad, isTrue);
      expect(
        const BookingsState(
          pendingStatus: BookingsStatus.loading,
          queueStatus: BookingsStatus.loading,
        ).isQueueFirstLoad,
        isTrue,
      );
    });

    test('an empty result is not a first load', () {
      const state = BookingsState(
        pendingStatus: BookingsStatus.success,
        queueStatus: BookingsStatus.failure,
      );

      expect(state.isPendingFirstLoad, isFalse);
      expect(state.isQueueFirstLoad, isFalse);
    });
  });
}
