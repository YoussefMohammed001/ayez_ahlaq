import 'package:ayez_ahlaq/core/di/sl.dart';
import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/routes/route_paths.dart';
import 'package:ayez_ahlaq/core/session/session_scope.dart';
import 'package:ayez_ahlaq/core/theme/light_theme.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/booking_addon.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/booking_drink.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/booking_slots.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/customer_booking.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/customer_booking_status.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/repos/i_customer_booking_repo.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/use_cases/create_booking_use_case.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/use_cases/get_booking_slots_use_case.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/use_cases/get_bookings_use_case.dart';
import 'package:ayez_ahlaq/features/customer/booking/presentation/manager/booking_flow_cubit.dart';
import 'package:ayez_ahlaq/features/customer/booking/presentation/manager/my_bookings_cubit.dart';
import 'package:ayez_ahlaq/features/customer/booking/presentation/pages/booking_summary_screen.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/entities/loyalty_card.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/entities/shop_loyalty.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/repos/i_loyalty_repo.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/domain/use_cases/get_shop_loyalty_use_case.dart';
import 'package:ayez_ahlaq/features/customer/loyalty/presentation/manager/shop_loyalty_cubit.dart';
import 'package:ayez_ahlaq/features/customer/shops/domain/entities/shop.dart';
import 'package:ayez_ahlaq/features/customer/shops/domain/entities/shop_detail.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const _readyCard = LoyaltyCard(
  shopId: 3,
  shopName: "Men's Club",
  barberId: 13,
  barberName: 'karam',
  programActive: true,
  visitsRequired: 4,
  completedCount: 4,
  remaining: 0,
  rewardAvailable: true,
  rewardsUsed: 0,
  message: '',
  rewardServiceTypeId: 1,
  rewardServiceName: 'قصة',
);

class _LoyaltyRepo implements ILoyaltyRepo {
  @override
  Future<Either<Failure, List<LoyaltyCard>>> getCards() =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, ShopLoyalty>> getShop(int shopId) async => Right(
    ShopLoyalty(
      shopId: 3,
      shopName: "Men's Club",
      enabled: true,
      visitsRequired: 4,
      endDate: DateTime(2026, 12, 13),
      message: '',
      cards: const [_readyCard],
    ),
  );
}

class _BookingRepo extends Fake implements ICustomerBookingRepo {
  bool? sentUseLoyaltyReward;

  @override
  Future<Either<Failure, BookingSlots>> getSlots({
    required int shopId,
    required int serviceTypeId,
    required String date,
  }) async => Right(
    BookingSlots(
      date: date,
      serviceTypeId: serviceTypeId,
      perBarber: const [],
      anyBarberSlots: const [],
    ),
  );

  @override
  Future<Either<Failure, List<CustomerBooking>>> getBookings() async =>
      const Right([]);

  @override
  Future<Either<Failure, (CustomerBooking, String)>> createBooking({
    required int shopId,
    required bool autoSelect,
    int? barberId,
    required int serviceTypeId,
    int? haircutStyleId,
    required String date,
    required String slotTime,
    required String paymentMethod,
    String? note,
    List<BookingAddon> addons = const [],
    List<BookingDrink> drinks = const [],
    bool useLoyaltyReward = false,
  }) async {
    sentUseLoyaltyReward = useLoyaltyReward;
    return Right((
      const CustomerBooking(
        id: 1,
        code: 'BK',
        status: CustomerBookingStatus.pending,
        shopId: 3,
        shopName: 'shop',
        barberId: 13,
        barberName: 'karam',
        serviceLabel: 'x',
        totalPrice: 0,
        bookingDate: '2026-11-17',
        slotTime: '10:00:00',
        paymentMethod: 'CASH',
        ratedBarber: false,
        ratedShop: false,
      ),
      'ok',
    ));
  }
}

void _ignoreAhemOverflow() {
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exception.toString().contains('overflowed')) return;
    original?.call(details);
  };
  addTearDown(() => FlutterError.onError = original);
}

Future<void> _pump(
  WidgetTester tester,
  _BookingRepo repo, {
  required int serviceTypeId,
}) async {
  _ignoreAhemOverflow();
  await sl.reset();
  SessionScope.reset();
  final loyaltyCubit = ShopLoyaltyCubit(GetShopLoyaltyUseCase(_LoyaltyRepo()))
    ..load(3);
  sl.registerFactory(() => MyBookingsCubit(GetBookingsUseCase(repo)));
  addTearDown(SessionScope.reset);
  await S.load(const Locale('ar'));

  final cubit = BookingFlowCubit(
    GetBookingSlotsUseCase(repo),
    CreateBookingUseCase(repo),
    GetBookingsUseCase(repo),
  );
  cubit.startFlow(
    const ShopDetail(
      shop: Shop(
        id: 3,
        name: 'shop',
        favorite: false,
        rating: 0,
        ratingCount: 0,
        loyaltyEnabled: true,
      ),
      barbers: [],
      haircutStyles: [],
      paymentMethods: [],
      addons: [],
    ),
  );
  cubit.selectService(
    serviceTypeId: serviceTypeId,
    serviceName: 'قصة',
    price: 100,
  );
  cubit.selectBarber(barberId: 13, barberName: 'karam');
  await cubit.loadSlots('2026-11-17');
  cubit.selectSlotTime('10:00:00');

  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cubit),
            BlocProvider.value(value: loyaltyCubit),
          ],
          child: const BookingSummaryScreen(),
        ),
      ),
      GoRoute(
        path: Routes.successScreen,
        builder: (_, _) => const Scaffold(body: Text('success')),
      ),
    ],
  );
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (_, _) =>
          MaterialApp.router(theme: lightTheme, routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _confirmBooking(WidgetTester tester) async {
  await tester.tap(find.text(S().confirmBooking));
  await tester.pumpAndSettle();
  await tester.tap(find.text(S().confirmBooking).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the rewarded service is free and asks for the reward', (
    tester,
  ) async {
    final repo = _BookingRepo();
    await _pump(tester, repo, serviceTypeId: 1);

    expect(find.byType(Switch), findsOneWidget);
    expect(find.text(S().loyaltyFreeTotal), findsOneWidget);
    expect(find.text(S().loyaltyFreePaymentNote), findsOneWidget);

    await _confirmBooking(tester);

    expect(repo.sentUseLoyaltyReward, isTrue);
  });

  testWidgets('turning the switch off keeps the price and the reward', (
    tester,
  ) async {
    final repo = _BookingRepo();
    await _pump(tester, repo, serviceTypeId: 1);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.text(S().loyaltyFreeTotal), findsNothing);
    expect(find.text(S().currencyEgp(100)), findsOneWidget);
    expect(find.text(S().loyaltyUseRewardOff), findsOneWidget);
    expect(find.text(S().loyaltyFreePaymentNote), findsNothing);

    await _confirmBooking(tester);

    expect(repo.sentUseLoyaltyReward, isFalse);
  });

  testWidgets('another service is charged and does not ask for the reward', (
    tester,
  ) async {
    final repo = _BookingRepo();
    await _pump(tester, repo, serviceTypeId: 3);

    expect(find.byType(Switch), findsNothing);
    expect(
      find.text(S().loyaltyRewardOtherService('karam', 'قصة')),
      findsOneWidget,
    );
    expect(find.text(S().currencyEgp(100)), findsOneWidget);

    await _confirmBooking(tester);

    expect(repo.sentUseLoyaltyReward, isFalse);
  });
}
