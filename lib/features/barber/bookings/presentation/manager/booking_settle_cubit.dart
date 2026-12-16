import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/booking_settle_decision.dart';
import '../../domain/entities/booking_settle_item.dart';
import '../../domain/use_cases/settle_bookings_use_case.dart';
import 'booking_settle_state.dart';

class BookingSettleCubit extends Cubit<BookingSettleState> {
  final SettleBookingsUseCase _settle;

  BookingSettleCubit(this._settle) : super(const BookingSettleState());

  Future<void> submit(
    int bookingId,
    BookingSettleDecision decision, {
    String? reason,
  }) async {
    if (state.isSubmitting) return;
    emit(const BookingSettleState(status: BookingSettleStatus.submitting));

    final trimmed = reason?.trim();
    final result = await _settle([
      BookingSettleItem(
        bookingId: bookingId,
        decision: decision,
        reason: trimmed == null || trimmed.isEmpty ? null : trimmed,
      ),
    ]);
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        BookingSettleState(
          status: BookingSettleStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) =>
          emit(const BookingSettleState(status: BookingSettleStatus.success)),
    );
  }
}
