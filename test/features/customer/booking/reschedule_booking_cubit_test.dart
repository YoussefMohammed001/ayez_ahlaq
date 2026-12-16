import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/booking_slot_barber.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/booking_slots.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/customer_booking.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/entities/customer_booking_status.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/repos/i_customer_booking_repo.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/use_cases/get_booking_slots_use_case.dart';
import 'package:ayez_ahlaq/features/customer/booking/domain/use_cases/reschedule_booking_use_case.dart';
import 'package:ayez_ahlaq/features/customer/booking/presentation/manager/reschedule_booking_cubit.dart';
import 'package:ayez_ahlaq/features/customer/booking/presentation/manager/reschedule_booking_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

CustomerBooking booking({
  bool autoSelect = false,
  String date = '2026-12-20',
}) => CustomerBooking(
  id: 138,
  code: 'B138',
  status: CustomerBookingStatus.confirmed,
  shopId: 3,
  shopName: 'shop',
  barberId: 5,
  barberName: 'barber',
  serviceTypeId: 2,
  autoSelect: autoSelect,
  canReschedule: true,
  serviceLabel: 'cut',
  totalPrice: 100,
  bookingDate: date,
  slotTime: '12:30:00',
  paymentMethod: 'CASH',
  ratedBarber: false,
  ratedShop: false,
);

class FakeRepo extends Fake implements ICustomerBookingRepo {
  bool rescheduleFails = false;
  Map<String, String>? lastReschedule;

  @override
  Future<Either<Failure, BookingSlots>> getSlots({
    required int shopId,
    required int serviceTypeId,
    required String date,
  }) => Future.value(
    const Right(
      BookingSlots(
        date: '2026-12-20',
        serviceTypeId: 2,
        perBarber: [
          BookingSlotBarber(
            barberId: 5,
            barberName: 'mine',
            durationMinutes: 30,
            slots: ['10:00', '10:30'],
          ),
          BookingSlotBarber(
            barberId: 9,
            barberName: 'other',
            durationMinutes: 30,
            slots: ['11:00'],
          ),
        ],
        anyBarberSlots: ['10:00', '10:30', '11:00'],
      ),
    ),
  );

  @override
  Future<Either<Failure, (CustomerBooking, String)>> rescheduleBooking({
    required int bookingId,
    required String date,
    required String slotTime,
  }) {
    lastReschedule = {'date': date, 'slotTime': slotTime};
    if (rescheduleFails) {
      return Future.value(Left(Failure('slot taken', 400, const {})));
    }
    return Future.value(Right((booking(date: date), 'done')));
  }
}

RescheduleBookingCubit buildCubit(FakeRepo repo) => RescheduleBookingCubit(
  GetBookingSlotsUseCase(repo),
  RescheduleBookingUseCase(repo),
);

void main() {
  test('a barber booking only offers the booked barber slots', () async {
    final cubit = buildCubit(FakeRepo());

    await cubit.loadSlots(booking(), '2026-12-20');

    expect(cubit.state.status, RescheduleBookingStatus.slotsLoaded);
    expect(cubit.state.slots, ['10:00', '10:30']);
  });

  test('an auto selected booking offers the shared slots', () async {
    final cubit = buildCubit(FakeRepo());

    await cubit.loadSlots(booking(autoSelect: true), '2026-12-20');

    expect(cubit.state.slots, ['10:00', '10:30', '11:00']);
  });

  test('rescheduling returns the updated booking and the message', () async {
    final repo = FakeRepo();
    final cubit = buildCubit(repo);

    final result = await cubit.reschedule(
      booking: booking(),
      date: '2026-12-22',
      slotTime: '10:30',
    );

    expect(result?.$1.bookingDate, '2026-12-22');
    expect(result?.$2, 'done');
    expect(repo.lastReschedule, {'date': '2026-12-22', 'slotTime': '10:30'});
    expect(cubit.state.isSubmitting, isFalse);
  });

  test('a rejected reschedule returns null and keeps the message', () async {
    final repo = FakeRepo()..rescheduleFails = true;
    final cubit = buildCubit(repo);

    final result = await cubit.reschedule(
      booking: booking(),
      date: '2026-12-22',
      slotTime: '10:30',
    );

    expect(result, isNull);
    expect(cubit.state.status, RescheduleBookingStatus.failure);
    expect(cubit.state.errorMessage, 'slot taken');
  });

  test('a booking moved to another day is not equal to the old one', () {
    expect(booking(date: '2026-12-22') == booking(), isFalse);
  });
}
