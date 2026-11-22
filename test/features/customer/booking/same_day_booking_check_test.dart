import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/booking_slots.dart';
import 'package:ayez_ahlaq/features/customer/shops/domain/entities/shop.dart';
import 'package:ayez_ahlaq/features/customer/shops/domain/entities/shop_detail.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/customer_booking.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/customer_booking_status.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/repos/i_customer_booking_repo.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/use_cases/create_booking_use_case.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/use_cases/get_booking_slots_use_case.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/use_cases/get_bookings_use_case.dart';
import 'package:ayez_ahlaq/features/customer/booking/presentation/manager/booking_flow_cubit.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

CustomerBooking _booking(String date, CustomerBookingStatus status) =>
    CustomerBooking(
      id: 1,
      code: 'BK',
      status: status,
      shopId: 3,
      shopName: 'shop',
      barberId: 13,
      barberName: 'karam',
      serviceLabel: 'x',
      totalPrice: 100,
      bookingDate: date,
      slotTime: '10:00',
      paymentMethod: 'CASH',
      ratedBarber: false,
      ratedShop: false,
    );

class _CountingRepo extends Fake implements ICustomerBookingRepo {
  int calls = 0;
  List<CustomerBooking> answer = const [];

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
  Future<Either<Failure, List<CustomerBooking>>> getBookings() async {
    calls++;
    return Right(answer);
  }
}

Future<BookingFlowCubit> _cubit(_CountingRepo repo) async {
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
  cubit.selectService(serviceTypeId: 1, serviceName: 'cut', price: 50);
  await cubit.loadSlots('2026-11-15');
  return cubit;
}

void main() {
  test(
    'with the bookings already loaded it does not call the server',
    () async {
      final repo = _CountingRepo();
      final cubit = await _cubit(repo);

      final found = await cubit.hasSameDayBooking(
        loaded: [_booking('2026-11-15', CustomerBookingStatus.confirmed)],
      );

      expect(found, isTrue);
      expect(repo.calls, 0);
    },
  );

  test(
    'loaded bookings of other days or finished ones do not conflict',
    () async {
      final repo = _CountingRepo();
      final cubit = await _cubit(repo);

      final found = await cubit.hasSameDayBooking(
        loaded: [
          _booking('2026-11-16', CustomerBookingStatus.confirmed),
          _booking('2026-11-15', CustomerBookingStatus.done),
        ],
      );

      expect(found, isFalse);
      expect(repo.calls, 0);
    },
  );

  test('without loaded bookings it asks the server once', () async {
    final repo = _CountingRepo()
      ..answer = [_booking('2026-11-15', CustomerBookingStatus.pending)];
    final cubit = await _cubit(repo);

    final found = await cubit.hasSameDayBooking();

    expect(found, isTrue);
    expect(repo.calls, 1);
  });
}
