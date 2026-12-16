import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/booking_slots.dart';
import '../../domain/entities/customer_booking.dart';
import '../../domain/use_cases/get_booking_slots_use_case.dart';
import '../../domain/use_cases/reschedule_booking_use_case.dart';
import 'reschedule_booking_state.dart';

class RescheduleBookingCubit extends Cubit<RescheduleBookingState> {
  final GetBookingSlotsUseCase _getSlots;
  final RescheduleBookingUseCase _reschedule;

  RescheduleBookingCubit(this._getSlots, this._reschedule)
    : super(const RescheduleBookingState());

  int _slotsRequestId = 0;

  Future<void> loadSlots(CustomerBooking booking, String date) async {
    final requestId = ++_slotsRequestId;
    emit(
      state.copyWith(status: RescheduleBookingStatus.loadingSlots, slots: []),
    );

    final result = await _getSlots(
      shopId: booking.shopId,
      serviceTypeId: booking.serviceTypeId,
      date: date,
    );
    if (requestId != _slotsRequestId) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RescheduleBookingStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (slots) => emit(
        state.copyWith(
          status: RescheduleBookingStatus.slotsLoaded,
          slots: _slotsFor(booking, slots),
        ),
      ),
    );
  }

  Future<(CustomerBooking, String)?> reschedule({
    required CustomerBooking booking,
    required String date,
    required String slotTime,
  }) async {
    emit(state.copyWith(status: RescheduleBookingStatus.submitting));

    final result = await _reschedule(
      bookingId: booking.id,
      date: date,
      slotTime: slotTime,
    );

    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: RescheduleBookingStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return null;
      },
      (updated) {
        emit(state.copyWith(status: RescheduleBookingStatus.slotsLoaded));
        return updated;
      },
    );
  }

  List<String> _slotsFor(CustomerBooking booking, BookingSlots slots) {
    if (booking.autoSelect) return slots.anyBarberSlots;

    return slots.perBarber
            .where((b) => b.barberId == booking.barberId)
            .firstOrNull
            ?.slots ??
        const [];
  }
}
