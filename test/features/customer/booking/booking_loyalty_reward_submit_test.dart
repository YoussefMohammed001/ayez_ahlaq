import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/booking_addon.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/booking_drink.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/booking_slots.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/customer_booking.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/repos/i_customer_booking_repo.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/use_cases/create_booking_use_case.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/use_cases/get_booking_slots_use_case.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/use_cases/get_bookings_use_case.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/customer_booking_status.dart';
import 'package:ayez_ahlaq/features/customer/booking/presentation/manager/booking_flow_cubit.dart';
import 'package:ayez_ahlaq/features/customer/shops/domain/entities/shop.dart';
import 'package:ayez_ahlaq/features/customer/shops/domain/entities/shop_detail.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

class _CapturingRepo extends Fake implements ICustomerBookingRepo {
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
        slotTime: '10:00',
        paymentMethod: 'CASH',
        ratedBarber: false,
        ratedShop: false,
      ),
      'ok',
    ));
  }
}

Future<BookingFlowCubit> _cubit(_CapturingRepo repo, {int? barberId}) async {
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
      ),
      barbers: [],
      haircutStyles: [],
      paymentMethods: [],
      addons: [],
    ),
  );
  cubit.selectService(serviceTypeId: 1, serviceName: 'cut', price: 100);
  cubit.selectBarber(barberId: barberId, barberName: 'karam');
  await cubit.loadSlots('2026-11-17');
  cubit.selectSlotTime('10:00');
  return cubit;
}

void main() {
  test('the reward is only requested when the customer asks for it', () async {
    final repo = _CapturingRepo();

    await (await _cubit(repo, barberId: 13)).submit();
    expect(repo.sentUseLoyaltyReward, isFalse);

    await (await _cubit(repo, barberId: 13)).submit(useLoyaltyReward: true);
    expect(repo.sentUseLoyaltyReward, isTrue);
  });

  test('no reward is requested when no barber is chosen', () async {
    final repo = _CapturingRepo();

    await (await _cubit(repo)).submit(useLoyaltyReward: true);

    expect(repo.sentUseLoyaltyReward, isFalse);
  });
}
