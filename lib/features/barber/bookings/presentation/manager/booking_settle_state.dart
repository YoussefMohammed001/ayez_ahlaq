import 'package:equatable/equatable.dart';

enum BookingSettleStatus { initial, submitting, success, failure }

class BookingSettleState extends Equatable {
  final BookingSettleStatus status;
  final String? errorMessage;

  const BookingSettleState({
    this.status = BookingSettleStatus.initial,
    this.errorMessage,
  });

  bool get isSubmitting => status == BookingSettleStatus.submitting;

  @override
  List<Object?> get props => [status, errorMessage];
}
