import 'package:equatable/equatable.dart';

enum RescheduleBookingStatus { loadingSlots, slotsLoaded, submitting, failure }

class RescheduleBookingState extends Equatable {
  final RescheduleBookingStatus status;
  final List<String> slots;
  final String? errorMessage;

  const RescheduleBookingState({
    this.status = RescheduleBookingStatus.loadingSlots,
    this.slots = const [],
    this.errorMessage,
  });

  bool get isSubmitting => status == RescheduleBookingStatus.submitting;

  RescheduleBookingState copyWith({
    RescheduleBookingStatus? status,
    List<String>? slots,
    String? errorMessage,
  }) {
    return RescheduleBookingState(
      status: status ?? this.status,
      slots: slots ?? this.slots,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, slots, errorMessage];
}
